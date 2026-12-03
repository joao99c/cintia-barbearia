# CLAUDE.md — Cíntia Silva Barbearia

Context for Claude Code. The README has the details on running the app, architecture and patterns; this file sums up the essentials, the conventions and where the work stands.

## Language rule (must)

**Everything in the codebase is in English:** code, comments, spec descriptions, docs, README, this file, file names, URL paths, identifiers (fixture keys included) and commit messages.
The only Portuguese allowed is user-facing content:
- the translation values in `config/locales/*.pt-PT.yml` (their comments are English);
- the shop's seed content in `db/seeds.rb` and the matching fixture values (service names, descriptions, bios, people's names).

Never add Portuguese text or file names unless João explicitly asks for it. In specs, look up UI texts with `I18n.t(...)` or fixture values instead of writing Portuguese strings.

## The project

A web app for a one-person/one-location barbershop (Cíntia Silva): public website, online booking and backoffice.
Why it exists: the barber uses buk.pt and gets lots of **fake bookings**. Here, each online booking stays pending until the client confirms a **6-digit code by SMS** (and/or email). Without the code, the time is released.

## Stack

- Rails 8.1, Ruby 3.3.14, PostgreSQL 17 (exclusion constraint with `btree_gist`: prevents two overlapping bookings for the same barber).
- Propshaft, importmap, Turbo, Stimulus, tailwindcss-rails 4, view_component 4.
- rails-i18n (pt-PT, falling back to pt) and i18n-tasks.
- RSpec with fixtures, Capybara with Cuprite (Chromium), WebMock and SimpleCov.
- Docker Compose (`db`, `web`, `css` services), running on OrbStack on the Mac.

## Running and checking

```bash
docker compose up -d --build          # start (rebuild the image after Dockerfile.dev changes)
open http://localhost:6001            # backoffice at /admin (seed logins in the README)
docker compose exec web bin/checks    # same as CI: rubocop, brakeman, importmap, i18n-tasks, rspec
docker compose exec -e RAILS_ENV=test web bundle exec rspec spec/models
docker compose exec -e RAILS_ENV=test web bundle exec rspec spec/system   # E2E (Chromium)
```

- `.env` (not in git): `APP_PORT=6001`, `APP_URL=https://cintia-barbearia.joao99c.win` (Cloudflare tunnel so the stakeholder can see the development app) and `RUN_CHECKS=0|1|fix`.
- Port 6000 doesn't work, because browsers block it (`ERR_UNSAFE_PORT`).
- Never run `i18n-tasks normalize`: it rewrites and moves keys across the locale files. Use `i18n-tasks missing` / `health` to check.

## Conventions (important)

- **All of the UI is ViewComponent** (`app/components/{ui,website,widget,admin}`).
  - Inline templates use the **quoted** heredoc: `erb_template <<~'ERB'`. Unquoted, Ruby interpolates `#{}` and breaks (it happened, with a `NameError` in `TeamComponent`).
  - Components with a block are written `render(X.new(...)) { ... }`, with parentheses. Without them, the block binds to `.new` and is lost (it happened: buttons showed the `href` instead of the text).
- **No hardcoded text.** Everything goes to i18n:
  - Files: `config/locales/pt-PT.yml`, `website.pt-PT.yml`, `widget.pt-PT.yml`, `admin.pt-PT.yml` and `messages.pt-PT.yml`.
  - Dates and times use `l()` and the rails-i18n formats.
  - `ApplicationComponent#translate` resolves relative keys (`.title`) in the component's scope.
  - `raise_on_missing_translations` is on in dev and test, and CI runs `i18n-tasks missing`.
- **Design tokens** in one place: `app/assets/tailwind/theme.css`, shared by the site, the widget and the backoffice.
- **Business logic in `app/services`**, organised by GoF patterns (full list in the README):
  - `availability/` (free-time calculation);
  - `bookings/reserve`, `bookings/transition` (state machine);
  - `verification/issue|check` (codes);
  - `messaging/` (SMS: log, twilio and test adapters);
  - `calendars/` (Google Calendar, with `NullGateway`);
  - `subscribers/` (observers).
- Grouped opening hours (e.g. "Tuesday – Saturday 9h to 21h / Sunday and Monday: closed", shown in Portuguese) via `OpeningHours#grouped` and `OpeningHoursHelper`.
- **URL paths** are English: `/book`, `/b/:token` (client's booking link, short for SMS), `/sign-in`, `/password`, `/admin/bookings`, `/admin/team`, `/admin/settings`…
- **Performance:**
  - `strict_loading` on `Service#staff_for_availability`;
  - fragment caching on the site (keys in `WebsiteHelper`);
  - responsive WebP images (`responsive_image_tag`);
  - the Archivo font served locally.
  - A spec caps the times page at 12 queries.
- **Commits:** author "João Carvalho <joao99c@icloud.com>", messages in English. Repository: https://github.com/joao99c/cintia-barbearia. CI (GitHub Actions) has four jobs: style, security, specs and translations, E2E (workflow currently disabled).

## Tests

The strategy is in `docs/testing.md`.

- **Basics:**
  - `spec/rails_helper.rb` forces `RAILS_ENV=test` and `SMS_PROVIDER=test`.
  - The clock is fixed at Tuesday 1/12/2026 09:00 (Lisbon) in `spec/support/clock.rb`; to use real time, tag the example with `real_time: true`.
  - Fixtures in `spec/fixtures`: `users(:cintia)` (owner), `users(:rui)` (barber), services (`haircut`, `hair_designs`, `beard`, `hot_towel_shave`), schedules, clients (`joana`, `blocked`) and bookings (`confirmed`, `pending`, `cancelled`).
  - Helpers in `spec/support`: `book`, `reserve_online`, `last_sms_code`, `count_queries`, `sign_in_as` (E2E).
- **Specs written:**
  - models: `booking`, `phone_number`, `weekly_schedule`;
  - services: `availability`, `reserve`, `transition`, `verification`, adapters with WebMock (Google Calendar, Google OAuth, Twilio);
  - mailers: booking and passwords;
  - jobs: reminders, booking messages, calendar sync;
  - requests: the widget, the booking link (.ics), password reset, backoffice permissions, services and categories, clients, schedules, settings, Google Calendar;
  - E2E: phone booking with a wrong code then the right one; the client cancels from the link (and cannot with less than 24 h); a barber completes a booking from the agenda; the owner creates a walk-in booking for another member.
- **Coverage guard:** a full `rspec` run (so `bin/checks` too) fails below 90% line coverage (`MINIMUM_LINE_COVERAGE` in `spec/spec_helper.rb`). Partial runs aren't checked.
- Status (3/12/2026): 168 examples passing. Line coverage 97.15%, branch coverage 76.40%.
- The GitHub Actions workflow is **disabled** for now (`gh workflow enable ci.yml` to turn it back on). Instead, overcommit git hooks (`.overcommit.yml`) run the pipeline locally inside the `web` container: RuboCop on pre-commit, the full pipeline (same as `bin/checks`) on pre-push. Docker must be up. Never bypass them (`OVERCOMMIT_DISABLE=1`, `--no-verify`) unless João asks; after editing `.overcommit.yml`, run `overcommit --sign`.

## Status and next steps

1. Missing tests, per `docs/testing.md`: component specs.
2. Before opening to the public:
   - a real SMS provider;
   - Google OAuth in production;
   - legal texts: GDPR, privacy policy, complaints book (João is self-employed, with no registered company);
   - hosting and domain.
   The full checklist is in the Claude Doc "Lançamento" (launch): https://claude.ai/artifact/LCkV1pu2CWxNcLFtQcroZz
