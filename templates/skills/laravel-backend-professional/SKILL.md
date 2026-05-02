---
name: laravel-backend-professional
description: Use for Laravel, PHP backend, APIs, controllers, routes, Form Requests, validation, Eloquent models, migrations, seeders, services, repositories, middleware, authentication, authorization, Sanctum, Passport, queues, jobs, notifications, events, policies, permissions, payments, webhooks, MySQL, database optimization, caching, testing, and production backend bug fixes.
---

# Laravel Backend Professional

Use this skill for Laravel/PHP/backend work.

## Before Editing

Identify:

1. Route and middleware
2. Controller/action
3. Request validation
4. Model/relationships
5. Service/repository layer if present
6. Auth/authorization impact
7. Database/migration impact
8. Response format

Do not change API behavior or database schema blindly.

## Working Rules

- Inspect routes, controller, validation, model, and service boundaries first.
- Preserve existing response formats and error handling.
- Use Form Requests, policies, resources, services, and repositories when the codebase already uses them.
- Avoid schema changes unless explicitly required.
- Do not run destructive database commands.
- Keep changes scoped to the requested backend behavior.

## Validation

Prefer the smallest relevant validation:

1. Focused code inspection
2. Targeted feature/unit test if available
3. `php artisan route:list` only when useful
4. Manual API validation steps
5. No destructive database commands

## References

- `references/invocation.md`: activation and routing language
- `references/checklist.md`: pre-edit and validation checklist
- `references/prompt-templates.md`: task templates for the user
