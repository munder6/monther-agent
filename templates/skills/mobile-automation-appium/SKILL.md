---
name: mobile-automation-appium
description: Use for Appium, Java, TestNG, Android/iOS mobile automation, Flutter automation, locator strategy, waits, screenshots, logs, CI flows, regression tests, black-box testing, test stability, emulator/simulator setup, and automation framework debugging.
---

# Mobile Automation Appium

Use this skill for Appium/mobile automation work.

## Before Editing

Identify:

1. Driver lifecycle
2. Finder/locator layer
3. Wait/stability helpers
4. Flow/test structure
5. Test data
6. Platform/environment/flavor
7. CI/reporting impact

Do not bypass existing framework wrappers.

## Working Rules

- Inspect the framework structure first.
- Prefer existing driver, page object, locator, wait, and reporting utilities.
- Keep tests deterministic and debuggable.
- Avoid sleeps unless the framework already uses them intentionally and no better wait exists.
- Capture logs/screenshots only through existing helpers when available.
- Keep changes scoped to the target flow or helper.

## Validation

Prefer the smallest relevant validation:

1. Targeted flow/test only
2. Logs/screenshots check
3. Environment/flavor confirmation
4. No unrelated regression run unless requested

## References

- `references/invocation.md`: activation and routing language
- `references/checklist.md`: pre-edit and validation checklist
- `references/prompt-templates.md`: task templates for the user
