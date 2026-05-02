# Laravel Checklist

Before editing:

1. Identify route and middleware.
2. Identify controller/action.
3. Identify request validation.
4. Identify model/relationships.
5. Identify service/repository layer if present.
6. Identify auth/authorization impact.
7. Identify database/migration impact.
8. Identify response format.

Validation:

1. Inspect changed code.
2. Run targeted feature/unit test if available and safe.
3. Run `php artisan route:list` only when useful.
4. Provide manual API validation steps.
5. Do not run destructive database commands.
