# Gym Squad
![CI](https://github.com/ualfaa091/gym-squad/actions/workflows/ci.yml/badge.svg)
![License: MIT](https://img.shields.io/badge/license-MIT-green.svg)

Gym Squad is a small group fitness tracker built as a Progressive Web App (PWA). It lets members record their daily gym attendance with a photo and see the group's activity through a shared feed, calendar, and statistics.

The project is designed for a closed group rather than as a public fitness platform. The frontend is hosted as a static site, while Supabase provides authentication, the PostgreSQL database, and photo storage.

## Features

- **Account registration and sign-in:** Members create an account and authenticate with Supabase Auth.
- **Membership approval:** New accounts remain pending until a group leader approves them.
- **Daily attendance:** Members can record an attendance entry by taking a photo with their device camera.
- **Shared activity feed:** The home view displays the group's attendance for the current day.
- **Daily history:** Browse attendance records from previous dates.
- **Calendar:** View attendance activity by member and month.
- **Statistics and rankings:** Review group activity and monthly attendance statistics.
- **Leader tools:** Manage membership requests and group members, restore removed members, and manage attendance history.
- **Installable PWA:** The app includes a web app manifest and service worker so it can be installed on supported devices.

## Technology

| Area | Technology |
| --- | --- |
| Frontend | HTML5, CSS3, JavaScript (ES6+) |
| UI approach | Vanilla JavaScript; no frontend framework |
| Backend services | Supabase |
| Authentication | Supabase Auth |
| Database | PostgreSQL |
| Photo storage | Supabase Storage |
| Charts | Chart.js |
| Hosting | GitHub Pages |
| PWA support | Web App Manifest and Service Worker |

## Architecture overview

```mermaid
flowchart TD
    Member[Group member]
    Browser[Browser / installed PWA]
    Static[GitHub Pages<br/>HTML, CSS and JavaScript]
    Auth[Supabase Auth]
    DB[(Supabase PostgreSQL<br/>RLS-protected tables)]
    Storage[(Private Supabase Storage<br/>Signed photo URLs)]
    Member --> Browser
    Browser --> Static
    Static --> Auth
    Static --> DB
    Static --> Storage
    DB -->|Attendance metadata| Static
    Storage -->|Temporary signed image URLs| Static
```

The browser communicates directly with Supabase. GitHub Pages serves the static application files; it is not an application backend.

## How it works

The application is a static frontend. It communicates directly with Supabase through the Supabase JavaScript client; there is no separate application server in this repository.

1. A member registers or signs in using Supabase Auth.
2. The application loads the member's profile from the database.
3. A newly registered member waits for approval before accessing the group features.
4. When a member records attendance, the browser captures an image using the device camera, converts it to JPEG with the Canvas API, and uploads it to Supabase Storage.
5. The attendance record is saved in PostgreSQL and linked to the member's profile.
6. The feed, daily history, calendar, and statistics query the database and render the results in the browser.

## Data model

The application uses two main tables in the `public` schema.

### `perfiles`

Stores the application profile associated with a Supabase Auth user.

| Column | Description |
| --- | --- |
| `id` | UUID of the associated Auth user; primary key |
| `nombre` | Member's display name |
| `creado_en` | Profile creation timestamp |
| `aprobado` | Whether the member has been approved to use the app |
| `es_lider` | Whether the member has leader privileges in the application |
| `activo` | Whether the member is currently active |

### `asistencias`

Stores attendance records.

| Column | Description |
| --- | --- |
| `id` | Attendance record UUID; primary key |
| `perfil_id` | Reference to the member in `perfiles` |
| `foto_url` | Object path of the attendance photo in Supabase Storage |
| `creado_en` | Attendance timestamp |

Each attendance record belongs to one profile. A profile can have multiple attendance records over time.

## Photo storage and access

Attendance photos are stored in the `fotos-gym` Supabase Storage bucket.

The bucket is private. The database stores each image's object path rather than a public URL. When the application needs to display attendance photos, it requests temporary signed URLs from Supabase Storage. These URLs expire after one hour.

The application uses Supabase Row Level Security (RLS) policies to control access to database records and storage operations.

- Public/anonymous database access to the application tables is revoked.
- A signed-in user can create only their own basic profile. The client cannot assign approval, active status, or leader privileges during profile creation.
- Only group leaders can approve or deactivate members. Column-level grants prevent client-side changes to the leader role.
- Approved, active members can read group attendance and private attendance photos.
- Attendance inserts must belong to the signed-in member.
- Storage uploads must use a filename prefixed with the uploader's Auth user ID.
- A database unique index enforces at most one attendance record per member and calendar day in the `Europe/Madrid` time zone.

The RLS helper functions are stored in a non-exposed `private` schema and use a fixed search path. The SQL migration is kept in `supabase/migrations/` so the access-control configuration can be reviewed with the application code.

## Progressive Web App and offline behaviour

The web app manifest provides the application name, icons, theme colours, and standalone display settings required for installation on supported browsers and devices.

The service worker caches the local application shell using a **Cache First** strategy for same-origin GET requests. This can allow the interface files to load from cache when the network is unavailable.

This does not make the entire application available offline. Authentication, database queries, photo uploads, and private photo access require a connection to Supabase.

## Project structure

```text
gym-squad/
├── app.js          # Application logic and Supabase integration
├── utils.js        # Shared date and photo-path utilities
├── supabase/migrations/ # Versioned database access-control changes
├── index.html      # Main application interface
├── style.css       # Layout and visual styles
├── sw.js           # Service worker and application-shell caching
├── manifest.json   # PWA metadata
├── icon-192.png    # PWA icon
├── icon-512.png    # PWA icon
├── tests/          # Automated unit tests
│   └── utils.test.js
├── .github/workflows/ci.yml # Continuous integration checks
├── package.json    # Test and syntax-check scripts
├── README.md       # Project documentation
└── LICENSE         # Project license
```

## Local development

The project does not require a frontend build step or package installation.

1. Clone the repository.
2. Open the project with a local static web server. Camera access generally requires a secure context, such as HTTPS or localhost.
3. Configure the Supabase project URL and the public anon key in the Supabase client initialization in `app.js`.
4. Create the database tables and configure the required Supabase Auth, Row Level Security, and Storage policies.
5. Open the local site in a browser and register or sign in with a test account.

Only the Supabase **publishable/anon key** belongs in a browser application. Never put a Supabase `service_role` key or other secret credentials in frontend code or in this repository. Access must be enforced by database and Storage policies, not by hiding interface elements.

## Deployment

The frontend is deployed as a static site through GitHub Pages. Updates to the application files are served from the repository's deployment branch. The service worker cache name is incremented when the cached application shell needs to be refreshed.

Supabase is managed separately from the GitHub Pages deployment. Changes to database schema, Row Level Security policies, authentication settings, or Storage configuration must be applied to the Supabase project.

## Limitations

- A network connection is required for authentication, database operations, photo uploads, and loading private photos.
- Signed photo URLs are temporary and are generated when attendance views are loaded.
- Camera availability depends on the browser, device permissions, and a secure browsing context.
- The application is intended for a small, private group and has not been presented as a general-purpose fitness service.

## Tests and code checks

The project uses Node.js built-in test runner, so no third-party test framework is required for the current unit tests.

Run the checks locally:

```bash
npm test
npm run check
```

The current unit tests cover the shared date-range and photo-path utilities. The Supabase access-control migration is versioned in the repository; the hosted database was updated separately. GitHub Actions runs the syntax checks and unit tests on pushes to `main` and on pull requests.

These checks do not replace browser-level testing of camera access, Supabase authentication, database permissions, or private photo delivery. Those flows should also be verified in a real browser with test accounts.
