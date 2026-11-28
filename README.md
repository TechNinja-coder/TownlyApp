# Townly

### See it. Report it. Help your neighborhood get heard.

Townly is a community-focused issue-reporting project built around a simple
idea: reporting a local problem should feel easy, and the people
responding to it should have a clear way to keep track.

The project has two experiences:

- **Townly App** gives residents a friendly mobile flow for describing an issue
  and where it is happening.
- **Townly Dashboard** gives a community team a place to review reports,
  spot patterns, and update their status.

Together, they turn an everyday observation: a pothole, a broken traffic
signal, or a streetlight that is out. And turns it into structured information that can be
reviewed and acted on. Townly is currently a prototype; it is not connected to
municipal service systems and does not automatically send  city crews.

## What makes Townly useful

- **A focused reporting flow.** Residents start with familiar issue categories
  and add a title, location, and description. Category-specific prompts help
  people include useful details instead of sending a vague message.
- **A welcoming first step.** The app avoids a password-based sign-in flow.
  It asks residents for contact details and consent before they continue.
- **A practical operations view.** The dashboard puts open and resolved reports
  in one place, with search, filters, summary counts, and charts by report name
  and location.
- **A complete product experiment.** Townly explores both sides of the
  reporting loop: submitting an issue from a phone and managing a queue from a
  web dashboard.
- **A foundation that can grow.** The mobile app and web dashboard work with
  shared report data, leaving room to improve triage, permissions, and
  integrations as the project develops.

## How it works

1. A resident opens Townly and enters their name, email, optional phone number,
   and consent.
2. They choose an issue type, then provide a title, location, and description.
3. The app saves the report to the shared database and associates it with the
   resident's session.
4. The dashboard loads report data so a community team can search,
   filter, add, resolve, reopen, or delete them.

The dashboard also summarizes open reports by name and location. The current
app focuses on submitting reports; status management is handled in the
dashboard.

## Built with

| Area | Technologies |
| --- | --- |
| iOS app | Swift, SwiftUI, Supabase Swift SDK |
| Web dashboard | Next.js 13, React 18, TypeScript |
| UI | Tailwind CSS, Radix UI components, Recharts |
| Backend | Supabase Auth, Postgres, Row Level Security |
| Deployment config | Netlify Next.js plugin |

## Project layout

```text
TownlyApp/
├── Townly/                         # SwiftUI app
│   ├── Configuration/              # Supabase client configuration
│   ├── Features/
│   │   ├── Onboarding/              # Resident onboarding
│   │   └── Reports/                 # Categories and report submission
│   └── Models/                      # App models
├── Townly.xcodeproj/                # Xcode project and Swift package setup
├── TownlyDashboard/                 # Next.js dashboard
│   ├── app/                         # Dashboard page and global styles
│   ├── components/                  # Reusable UI
│   ├── lib/                         # Supabase client and helpers
│   └── supabase/migrations/         # Dashboard SQL migration
└── supabase/reports.sql             # App-oriented User and Reports SQL
```

## Try it locally

### Prerequisites

**For Townly App**

- macOS and Xcode with an SDK and simulator compatible with the project
  settings

Xcode resolves the Supabase Swift package declared by the project.

**For Townly Dashboard**

- Node.js and npm

The dashboard's `package-lock.json` is checked in; use `npm ci` for a
reproducible dependency install.

### Run the iOS app

From this directory:

1. Open `Townly.xcodeproj` in Xcode.
2. Select the `MyApp` scheme and an iOS simulator or connected device.
3. Build and run. The app is already configured to use its included Supabase
   project.

### Run the dashboard

From this directory:

```sh
cd TownlyDashboard
npm ci
npm run dev
```

Then open [http://localhost:3000](http://localhost:3000).

The default Supabase URL and publishable key are configured in
[`TownlyDashboard/next.config.js`](./TownlyDashboard/next.config.js), so a
fresh browser does not need values entered in Settings. The dashboard's
Settings dialog is still available as a per-browser override; saved values
take precedence over the defaults and are stored in local storage.

### Dashboard commands

Run these from `TownlyDashboard/`:

| Command | Purpose |
| --- | --- |
| `npm run dev` | Start the local development server |
| `npm run build` | Create a production build |
| `npm start` | Serve the production build |
| `npm run lint` | Run Next.js lint checks |
| `npm run typecheck` | Run TypeScript without emitting files |

### Deploy the dashboard to Netlify

The `TownlyDashboard/netlify.toml` file configures the Next.js build command
and Netlify plugin. Set `TownlyDashboard/` as the Netlify base directory and
deploy. The Supabase defaults in `next.config.js` are included at build time;
update them for the target project before deploying. Only use a publishable or
legacy `anon` key.

## Current prototype scope

Townly demonstrates report submission and lightweight report management. It
does not currently include:

- A municipal-service integration or automatic work-order dispatch
- Push notifications or automatic status updates to residents
- A dashboard sign-in or role-based operator interface
- A unified, production-ready database schema for both clients

These are useful next steps, not features to assume are already implemented.

## Database overview

Supabase is Townly's shared backend. At a high level, it provides:

- **Authentication:** the iOS app uses an anonymous auth session for a
  password-free start.
- **Resident profiles:** the app saves a resident's supplied contact details
  and uses the profile to personalize the experience.
- **Reports:** submitted issues are associated with a resident and include
  their title, location, description, and resolution state.
- **Dashboard data:** the web dashboard reads reports to show open/resolved
  totals and location/name summaries, and supports basic report management.
- **Access control:** Postgres Row Level Security (RLS) is intended to define
  which residents and operators can access each record.

The project includes SQL definitions in
[`supabase/reports.sql`](./supabase/reports.sql) and
[`TownlyDashboard/supabase/migrations/20261023005721_create_reports_table.sql`](./TownlyDashboard/supabase/migrations/20261023005721_create_reports_table.sql).
They are currently different schema drafts: the app expects `"User"` and
`"Reports"` with resident ownership, while the dashboard migration defines a
lowercase `reports` table with a different set of fields. Aligning the schema
and RLS policies is a next step before relying on both clients against one
database or using real data.

## Security notes

- Supabase publishable and legacy `anon` keys are client identifiers, not
  authorization rules. **Never** put a `service_role` or secret key in the iOS
  app, dashboard code, or a `NEXT_PUBLIC_` variable.
- The iOS app currently reads its URL and key from Swift source. The dashboard
  includes its defaults in the Next.js client bundle. Both are visible in
  distributed builds; use publishable keys only.
- Dashboard Settings are stored in browser local storage. They are convenient
  for development, not a secure secret store.
- Keep RLS enabled and use least-privilege policies before using real user data.

## Troubleshooting

- **Dashboard reports it is not configured:** check the Supabase defaults in
  `TownlyDashboard/next.config.js`, or open Settings to inspect or override the
  current browser's saved values.
- **Dashboard shows a relation, column, or permission error:** the current
  dashboard migration does not match the table and fields its UI queries.
- **iOS authentication or report submission fails:** check the Supabase
  project's authentication and RLS policies, and confirm the database schema
  matches the app's `User`/`Reports` requests.
- **The clients show different data:** verify they use the same Supabase
  project and compatible table/schema configuration.
