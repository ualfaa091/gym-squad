# Security Policy

## Supported deployment

The production application is hosted as a static site and uses Supabase for authentication, database access, and private photo storage.

## Reporting a vulnerability

Please do not publish exploitable details, personal data, access tokens, signed photo URLs, or database credentials in a public issue.

Report suspected vulnerabilities privately to the repository maintainer through GitHub. If GitHub private vulnerability reporting is enabled for this repository, use the repository's **Security** tab to submit an advisory.

Include:
- A concise description of the affected feature.
- The security impact you observed.
- Reproduction steps using test accounts and non-production data.
- Any suggested mitigation.

## Security expectations

- Never commit Supabase service-role keys, passwords, access tokens, or other secrets.
- The Supabase publishable/anon key may be used in the browser, but it is not an authorization boundary.
- Enforce access through Row Level Security and Storage policies, not frontend visibility checks.
- Keep attendance photos in a private Storage bucket and use short-lived signed URLs for display.
- Test permission changes with separate member, leader, and pending-user accounts.
- Avoid testing destructive actions against real group data.

## Scope

The application is intended for a small, private group. Security reports should focus on the deployed application, its Supabase configuration, authentication, database policies, and photo storage.
