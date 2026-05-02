---
name: flutter-professional
description: Use for Flutter, Dart, mobile app development, widgets, screens, GetX, Riverpod, Firebase, Dio, API integration, Google Maps, routing, state management, performance, architecture, refactoring, forms, localization, and production mobile bug fixes.
---

# Flutter Professional

Use this skill for Flutter/Dart/mobile app work.

## Before Editing

Identify:

1. State management
2. Screen/widget
3. Controller/provider/notifier/bloc
4. Model/entity
5. Service/repository/API layer
6. Routing
7. Environment/flavor impact

Do not write code before understanding the relevant architecture.

## Working Rules

- Inspect the affected files first.
- Preserve existing architecture and naming.
- Do not bypass existing wrappers for APIs, routing, localization, or state.
- Keep changes scoped to the requested behavior.
- Avoid broad refactors unless they are required for the fix.
- Do not add dependencies without a clear need.
- Treat rebuild/performance impact as part of the implementation.

## Validation

Prefer the smallest relevant validation:

1. Focused code inspection
2. `flutter analyze` only when safe/useful
3. Targeted test if available
4. Manual validation steps

## References

- `references/invocation.md`: activation and routing language
- `references/checklist.md`: pre-edit and validation checklist
- `references/prompt-templates.md`: task templates for the user
