---
name: nextjs-professional
description: Use for Next.js, React, TypeScript, JavaScript frontend, App Router, Pages Router, server/client components, Tailwind CSS, shadcn/ui, API integration, auth UI, forms, validation, SEO, performance, responsive UI, dashboards, SaaS frontends, hydration, SSR, and SSG.
---

# Next.js Professional

Use this skill for Next.js/React/frontend work.

## Before Editing

Identify:

1. App Router or Pages Router
2. Affected route/page/component
3. Server/client component boundary
4. Rendering mode
5. Styling system
6. State management
7. API/auth integration
8. SEO/performance impact

Do not add broad `use client` directives without need.

## Working Rules

- Inspect routes/components before editing.
- Preserve existing component boundaries and data-fetching patterns.
- Use the existing styling system and UI primitives.
- Keep UX responsive and accessible.
- Avoid landing-page-style layouts for operational apps unless requested.
- Do not add dependencies without a clear need.

## Validation

Prefer the smallest relevant validation:

1. Focused code inspection
2. TypeScript check only when safe/useful
3. ESLint only when safe/useful
4. Targeted test if available
5. Manual validation steps

## References

- `references/invocation.md`: activation and routing language
- `references/checklist.md`: pre-edit and validation checklist
- `references/prompt-templates.md`: task templates for the user
