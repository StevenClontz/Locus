# Locus

Locus is a service of [JoyfulMath.org](https://joyfulmath.org) that
connects those who love math.

## Stack

- Ruby 3.4 / Rails 8.1
- PostgreSQL
- Hotwire (Turbo + Stimulus) via importmap
- Tailwind CSS v4 (`tailwindcss-rails`, no Node build step)
- Solid Queue, Solid Cache, Solid Cable

## Development (GitHub Codespaces)

This repo uses the default Codespaces image, with no custom devcontainer.

```sh
bin/setup   # installs/starts PostgreSQL, bundles gems, prepares the database, starts the server
bin/dev     # starts the server (and PostgreSQL, if it stopped) on port 3000
```

`bin/setup --skip-server` prepares everything without starting the server.
`bin/postgres` installs PostgreSQL (via apt) on first run, starts it, and creates a
superuser role for the current user. The databases connect over the local socket,
so no password is needed.

The same steps work on any Debian/Ubuntu machine with passwordless `sudo`.

## Checks

```sh
bin/rails test
bin/rubocop
bin/brakeman --no-pager
bin/bundler-audit
bin/importmap audit
```
