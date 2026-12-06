# Locus

Locus is a service of [JoyfulMath.org](https://joyfulmath.org) that
connects those who love math.

## Stack

- Ruby 3.4 / Rails 8.1
- PostgreSQL
- Hotwire (Turbo + Stimulus) via importmap
- Tailwind CSS v4 (`tailwindcss-rails`, no Node build step)
- Solid Queue, Solid Cache, Solid Cable
- Active Storage (local disk in development) for collection icons and banners and
  for files uploaded through the Markdown editor; libvips resizes images

## Development (GitHub Codespaces)

This repo uses the default Codespaces image, with no custom devcontainer.

```sh
bin/setup   # installs/starts PostgreSQL, bundles gems, prepares the database, starts the server
bin/dev     # starts the server (and PostgreSQL, if it stopped) on port 3000
```

`bin/setup --skip-server` prepares everything without starting the server.
`bin/packages` installs other system libraries the app needs (libvips, for
resizing uploaded images).
`bin/postgres` installs PostgreSQL (via apt) on first run, starts it, and creates a
superuser role for the current user. The databases connect over the local socket,
so no password is needed.

The same steps work on any Debian/Ubuntu machine with passwordless `sudo`.

### Accounts

People sign in with emailed, single-use links (Devise with
`devise-passwordless`); there are no passwords. In development, sent emails
appear at `/letter_opener`, and their links point at the Codespaces forwarded
URL for port 3000. The seeds create two accounts: `admin@example.com` (a site
admin) and `organizer@example.com` (an admin of the demo workshop).

- **Site admins** can manage everything. Grant or remove the role with
  `bin/rails "users:make_admin[email]"` and `bin/rails "users:revoke_admin[email]"`.
- **Collection admins** manage a collection, its subcollections and their pages.
  They are listed in the collection's "Admin emails" field; listing an email
  with no account creates one, and that person fills in their profile the
  first time they sign in.

## Production

Production runs on Hatchbox (JoyfulMathOrgServer). The primary database is
PostgreSQL (`DATABASE_URL`). Solid Cache, Solid Queue and Solid Cable each use
a Hatchbox SQLite database, attached to the app under these environment
variables, which hold the database file paths:

| Database | Environment variable  |
| -------- | --------------------- |
| cache    | `CACHE_DATABASE_PATH` |
| queue    | `QUEUE_DATABASE_PATH` |
| cable    | `CABLE_DATABASE_PATH` |

Email is sent through Postmark. Set:

| Environment variable | Purpose |
| -------------------- | ------- |
| `APP_HOST`           | Public hostname, used in links in emails |
| `POSTMARK_API_TOKEN` | Postmark server API token |
| `MAIL_FROM`          | Sender, e.g. `Locus <no-reply@joyfulmath.org>` (the default); must be a Postmark sender signature or verified domain |

Either `bin/rails db:prepare` or `bin/rails db:migrate` sets up all four
databases. Background jobs need a Solid Queue worker: run `bin/jobs` as a
process, or set `SOLID_QUEUE_IN_PUMA=1` to run it inside Puma.

## Checks

```sh
bin/rails test
bin/rubocop
bin/brakeman --no-pager
bin/bundler-audit
bin/importmap audit
```
