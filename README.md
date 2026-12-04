# ACME Salary Management

Employee compensation management platform for an organisation of ~10,000 employees.

**Stack:** Ruby on Rails 8.1 (API mode) · PostgreSQL 17 · React + Vite + Material UI · RSpec · Heroku

## Architecture

One repository, deployed as **one Heroku app** that serves both the API and the React frontend from a
single origin (no CORS, one dyno, one pipeline).

| Request | Served by |
|---|---|
| `/api/v1/*` | Rails API controllers (JSON only; unknown paths get a JSON 404) |
| `/assets/*` | Fingerprinted Vite build output in `public/assets/`, cached for a year |
| Any other HTML page navigation | `FrontendController` → React shell (`frontend/dist/index.html`), `Cache-Control: no-cache` |
| `/up` | Rails health check |

The React shell is kept out of `public/` on purpose: everything in `public/` is cached for a year, but
the shell must be revalidated on each load so new deploys appear immediately. Which requests count as
page navigations is decided by `FrontendRouteConstraint`: client-side routes must not contain dots.

API errors use one envelope: `{ "error": { "code": "not_found", "message": "..." } }`.

## Local development

### Prerequisites

| Tool | Version | Pinned in |
|---|---|---|
| Ruby | 3.4.13 | `.ruby-version` (also read by the `Gemfile` and Heroku) |
| Node.js | 22 LTS | `.node-version`, `package.json` `engines` |
| PostgreSQL | 17 | CI service image, Heroku add-on version |

### Setup

```bash
cp .envrc.example .envrc     # adjust paths for your machine; .envrc is gitignored
source .envrc                # or use direnv

# Compile the pg gem against your PostgreSQL 17 libpq (one-time, stored in .bundle/config)
bundle config set --local build.pg --with-pg-config="$(which pg_config)"

bin/setup --skip-server      # installs gems, creates and migrates the databases
```

`config/database.yml` reads the standard libpq variables `PGHOST`, `PGPORT`, `PGUSER` and `PGPASSWORD`,
defaulting to `localhost:5433`, so the app never falls back to another PostgreSQL server by accident.

The `pg` gem is compiled from source (`force_ruby_platform` in the `Gemfile`) so that it links against
the installed PostgreSQL client library, not the copy bundled with the precompiled gem.

### Run

```bash
bin/rails server             # API on http://localhost:3000
```

### Tests and quality checks

```bash
bundle exec rspec            # test suite
bin/ci                       # everything CI runs: setup, RuboCop, bundler-audit, Brakeman, RSpec
```

GitHub Actions runs the same checks on every push and pull request, against a PostgreSQL 17 service.

## Deployment (Heroku)

One-time app setup:

```bash
heroku create <app-name>
heroku buildpacks:add --index 1 heroku/nodejs   # builds the React frontend (npm run heroku-postbuild)
heroku buildpacks:add --index 2 heroku/ruby     # installs gems, runs Rails
heroku addons:create heroku-postgresql:essential-0 --version 17
heroku config:set RAILS_MASTER_KEY="$(cat config/master.key)"
```

Every deploy (`git push heroku main`):

1. **Node buildpack**: `npm run heroku-postbuild` builds `frontend/` and copies its assets into `public/assets`.
2. **Ruby buildpack**: `bundle install` (Ruby version from `.ruby-version`).
3. **Release phase** (`Procfile`): `bin/rails db:migrate` runs before the new release goes live.
4. **Web**: Puma serves the API and the frontend. TLS ends at Heroku's router; Rails trusts it
   (`assume_ssl`) and enforces HTTPS with HSTS (`force_ssl`).

The database connection in production comes only from `DATABASE_URL`, which Heroku sets.
