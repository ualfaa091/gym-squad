# Contributing

Thanks for taking an interest in Gym Squad.

## Before making changes

- Read the project README and understand the current Supabase data model.
- Keep changes focused and avoid unrelated rewrites.
- Do not introduce new frameworks or dependencies without a clear reason.
- Never commit credentials, private keys, signed photo URLs, or real member data.

## Development checks

The project uses Node.js built-in tests and syntax checks:

```bash
npm test
npm run check
```

Run both checks before submitting a change.

## Database changes

- Keep SQL changes reviewable and versioned under `supabase/migrations/`.
- Consider existing production records before adding constraints or changing column semantics.
- Review Row Level Security and Storage policies whenever tables or storage operations change.
- Do not use production member accounts or real attendance records for destructive tests.

## Pull requests

Describe the problem, the approach, and any user-visible changes. Include screenshots for visual changes and explain any required Supabase configuration updates.
