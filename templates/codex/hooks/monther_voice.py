#!/usr/bin/env python3
"""Best-effort Codex voice hook for Monther Agent.

The script is intentionally defensive because Codex hook payloads can vary
between builds. It reads argv, stdin, and common environment variables, then
speaks only when /usr/bin/say is available.
"""

from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path
from typing import Any


HOME = Path.home()
CODEX_DIR = HOME / ".codex"
MODE_FILE = CODEX_DIR / "monther_voice_mode"
STATE_FILE = CODEX_DIR / "monther_voice_state.json"
SAY_BIN = "/usr/bin/say"


def flatten(value: Any) -> str:
    if isinstance(value, dict):
        return " ".join(flatten(item) for item in value.values())
    if isinstance(value, list):
        return " ".join(flatten(item) for item in value)
    return str(value)


def read_stdin() -> str:
    if sys.stdin.isatty():
        return ""
    try:
        return sys.stdin.read()
    except Exception:
        return ""


def collect_text() -> str:
    parts = [" ".join(sys.argv[1:]), read_stdin()]
    for key in ("CODEX_PROMPT", "CODEX_EVENT", "CODEX_HOOK_EVENT", "CODEX_APPROVAL_REASON"):
      value = os.environ.get(key)
      if value:
          parts.append(value)

    text = " ".join(parts)
    stripped = text.strip()
    if stripped.startswith("{") and stripped.endswith("}"):
        try:
            text = f"{text} {flatten(json.loads(stripped))}"
        except Exception:
            pass
    return text


def read_mode() -> str:
    try:
        mode = MODE_FILE.read_text(encoding="utf-8").strip().lower()
    except Exception:
        mode = "quiet"
    return mode if mode in {"off", "quiet", "full"} else "quiet"


def write_mode(mode: str) -> None:
    CODEX_DIR.mkdir(parents=True, exist_ok=True)
    MODE_FILE.write_text(f"{mode}\n", encoding="utf-8")


def read_state() -> dict[str, Any]:
    try:
        return json.loads(STATE_FILE.read_text(encoding="utf-8"))
    except Exception:
        return {}


def write_state(state: dict[str, Any]) -> None:
    CODEX_DIR.mkdir(parents=True, exist_ok=True)
    STATE_FILE.write_text(json.dumps(state, sort_keys=True), encoding="utf-8")


def say(message: str, *, force: bool = False) -> None:
    mode = read_mode()
    if mode == "off" and not force:
        return
    if not Path(SAY_BIN).exists() and not shutil.which("say"):
        return
    try:
        subprocess.run([SAY_BIN, message], check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        return


def is_monther_activation(text: str) -> bool:
    return "/monther" in text or "$monther-agent" in text


def is_monther_command(text: str) -> bool:
    return bool(re.search(r"(^|\s)/(monther|skill)\b", text)) or "$monther-agent" in text


def main() -> int:
    raw = collect_text()
    text = raw.lower()
    event = " ".join(sys.argv[1:]).lower()

    if "/monther voice off" in text:
        say("Monther voice off", force=True)
        write_mode("off")
        return 0
    if "/monther voice quiet" in text:
        write_mode("quiet")
        say("Monther voice quiet", force=True)
        return 0
    if "/monther voice full" in text:
        write_mode("full")
        say("Monther voice full", force=True)
        return 0

    mode = read_mode()
    if mode == "off":
        return 0

    state = read_state()
    now = time.time()

    if is_monther_activation(text):
        state.update({"active": True, "last_activation": now})
        write_state(state)
        say("Monther Agent Activated")
        return 0

    permission_words = ("permission", "approval", "approve", "requires your permission")
    if "permission" in event or any(word in text for word in permission_words):
        say("Monther Requires your permission")
        return 0

    stop_words = ("stop", "finished", "complete", "completed", "done")
    if "stop" in event or any(word in text for word in stop_words):
        last_activation = float(state.get("last_activation", 0) or 0)
        if now - last_activation > 8:
            say("Monther Finished the Task")
        return 0

    if state.get("active") and mode == "full" and not is_monther_command(text) and text.strip():
        say("Monther Started the Task")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
