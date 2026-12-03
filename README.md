# Cíntia Silva Barbearia — prototype v0.1

A Ruby on Rails app built for **a single barbershop**:

- **Public website** (`/`) with services and prices read from the database.
- **Booking widget** in Stimulus, no login. It opens in a dialog on the site itself, or at `/book`. The client confirms the booking with a code sent by SMS and/or email.
- **Backoffice** (`/admin`) for the team: agenda, bookings, clients, services, team members, schedules, time off and settings.
- **Google Calendar** per team member:
  - bookings show up in their personal calendar;
  - personal appointments block times on the site.

> **Status:** runs in Docker; `bin/checks` passes (RuboCop, Brakeman, i18n-tasks, RSpec and E2E, with line coverage at 97%). The GitHub Actions workflow is disabled for now.
> Not yet open to the public: see "Suggested next steps".

All code, comments, docs and file names are in English. The only Portuguese in the codebase is the user-facing content: the translation files in `config/locales/` and the shop's seed content (service names, descriptions, bios).

---

## Running (Docker)

```bash
docker compose up --build
```

| What | Where |
|---|---|
| Website | http://localhost:6001 |
| Direct booking | http://localhost:6001/book |
| Backoffice | http://localhost:6001/admin |
| Login (seeds) | `cintia@example.com` / `barbearia2026` (owner) · `colaborador@example.com` / `barbearia2026` |

In development:
- **SMS** are not sent. The text (with the code) shows up in the `web` container log.
- **Emails** are saved in `tmp/mails/`.

Useful commands:

```bash
docker compose exec web bin/rails db:seed      # restore the initial data (idempotent)
docker compose exec web bin/rails console
docker compose exec -e RAILS_ENV=test web bundle exec rspec
```

### Tests

RSpec, fixtures and E2E with Capybara: the full strategy is in [`docs/testing.md`](docs/testing.md).

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rspec              # everything (E2E uses the image's Chromium)
docker compose exec -e RAILS_ENV=test web bundle exec rspec spec/system  # E2E only
```

### Checks and CI

- `docker compose exec web bin/checks`: RuboCop, Brakeman, `importmap audit`, missing i18n keys and RSpec, the same steps as GitHub Actions (`.github/workflows/ci.yml`). `bin/checks --fix` autocorrects style first.
- **Coverage guard:** a full spec run fails if line coverage drops below 90% (`spec/spec_helper.rb`).
- The GitHub Actions workflow is disabled for now; turn it back on with `gh workflow enable ci.yml`.
- **Git hooks ([overcommit](https://github.com/sds/overcommit))** run the same pipeline automatically, inside the `web` container (Docker must be up):
  - pre-commit: RuboCop, when Ruby files are staged;
  - pre-push: RuboCop, Brakeman, `importmap audit`, `i18n-tasks missing` and every spec (E2E and the coverage guard included).

  Set up once per clone, on the Mac (any Ruby works, since it only runs the hooks):
  ```bash
  gem install overcommit && overcommit --install
  ```
  After changing `.overcommit.yml`, run `overcommit --sign`. To skip the hooks in an emergency: `OVERCOMMIT_DISABLE=1 git push`.
- With `RUN_CHECKS=1` (or `fix`) in `.env`, the checks run when Docker starts and the result goes to the log.

### Performance

- **Photos:** each photo on the site exists as `app/assets/images/website/<name>-{480,800,1100}.webp`, already black and white. The `responsive_image_tag "website/<name>"` helper builds the `srcset`. To replace a photo, generate the three widths with the same name.
- **Font:** Archivo is served by the site itself (`app/assets/fonts`), with `preload`.
- **Cache:** the site's services, team, opening hours and footer are cached. Keys change by themselves when the data, components or texts change (`WebsiteHelper`). In development, fragment caching is toggled with `bin/rails dev:cache`.
- **Google Calendar:** one request per 21-day window (cached for 2 minutes), with at most 3 s to connect and 5 s to read; if Google fails, the agenda keeps working with the app's own data.

### Showing the app through a Cloudflare tunnel

1. Create a `.env` file at the root (it is not in git):
   ```
   APP_PORT=6001
   APP_URL=https://barbershop.example.com
   ```
2. In Cloudflare Zero Trust, point the tunnel's public hostname to `http://localhost:6001`.
3. Protect the hostname with a **Cloudflare Access** rule (for example, an email code for authorized addresses only). The development app uses the seed passwords and shows detailed errors, so it must not be open to everyone.
4. `docker compose up -d`.

Port 6000 does not work: Chrome and Firefox block it (`ERR_UNSAFE_PORT`).

---

## Architecture

```
app/
  assets/tailwind/
    theme.css            ← shared DESIGN TOKENS (site + widget + backoffice)
    application.css      ← single Tailwind 4 entry point
  components/            ← ALL of the UI is ViewComponent
    ui/                  ← generic pieces: Button, Card, Badge, Field, Icon, Flash…
    website/             ← site sections: Hero, Services, Team, Visit, FAQ, Footer…
    widget/              ← booking steps: Frame, ServiceList, SlotPicker, Summary, Modal
    admin/               ← Shell (menus), Agenda, BookingRow, DateNav
  controllers/
    website_controller.rb
    widget/              ← public booking flow (turbo-frame "booking")
    admin/               ← backoffice
  services/              ← business logic, kept out of the controllers
    availability/        ← free-time calculation
    bookings/            ← Reserve, Transition
    verification/        ← Issue, Check (SMS/email codes)
    messaging/           ← Notifier + SMS providers
    calendars/           ← Google Calendar
    subscribers/         ← reactions to booking events
  form_builders/         ← TailwindFormBuilder: every form looks the same
  javascript/controllers ← Stimulus: booking-modal, otp, menu, dismiss, auto-submit…
```

### Design patterns (Gang of Four) and where they live

| Pattern | Where | What for |
|---|---|---|
| **Command** | `ApplicationCommand`, `Bookings::Reserve`, `Bookings::Transition`, `Verification::Issue/Check` | Each use case in a class with `.call` and a `Result` |
| **State** | `Booking::TRANSITIONS` + `transition_to!` | The booking life cycle without scattered `if`s |
| **Observer** | `BookingEvents` + `Subscribers::*` | Confirming/cancelling notifies the client and Google without coupling code |
| **Strategy + Factory Method** | `Messaging::SmsProviders.build` | Switch SMS provider through the `SMS_PROVIDER` variable |
| **Adapter** | `Calendars::GoogleGateway`, `SmsProviders::Twilio` | External APIs behind a simple interface |
| **Null Object** | `Calendars::NullGateway` | A member without Google connected (code never asks "is it connected?") |
| **Composite** | `Availability::BusySources::Composite` | Bookings, time off and Google added up as a single "busy" source |
| **Template Method** | `SmsProviders::Base#deliver` → `#transmit` | Shared validation and logging, provider-specific sending |
| **Facade** | `Messaging::Notifier` | A single place to "notify the client" (SMS and email) |
| **Singleton** | `Business.current` | Single business (ready for multi-business later) |

Other decisions:

- **Overlapping bookings are impossible at the database level.** A PostgreSQL exclusion constraint (`bookings_no_overlap`) stops the same member from having two overlapping active bookings, even with simultaneous requests.
- **Temporary hold:** the time is held for `hold_minutes` while the client confirms the code. If they don't, it expires.
- **Codes:**
  - stored only as an HMAC;
  - valid for 10 minutes, with at most 5 attempts;
  - at most 5 codes per number per hour;
  - `rate_limit` in the controllers.
- **Plain Ruby availability core** (`Availability::Calculator`): testable without Rails or a database.

---

## Texts and translations (i18n)

No visible text is written in the code: it all lives in `config/locales/`.

| File | What |
|---|---|
| `pt-PT.yml` | Base: date and currency formats, models, statuses, opening hours, our own validation messages |
| `website.pt-PT.yml` | Site sections (`website.hero_component.*`, …) |
| `widget.pt-PT.yml` | Online booking steps |
| `admin.pt-PT.yml` | Backoffice and UI components |
| `messages.pt-PT.yml` | SMS, emails, use-case errors, sign-in and notices |

- Generic Rails texts (validations, numbers, "3 days ago") come from the **rails-i18n** gem. The app uses `pt-PT` with a fallback to the gem's `pt`: anything we want different is overridden in our own file.
- Views use *lazy lookup* (`t(".title")` in `admin/services/index` → `admin.services.index.title`).
- In components, `t(".title")` looks up the component's scope (`Website::HeroComponent` → `website.hero_component.title`).
- In development and tests, a missing translation raises an error (`raise_on_missing_translations`).
- `docker compose exec web bundle exec i18n-tasks health` lists missing and unused keys.
- To add English for users: copy the files to `*.en.yml`, translate them and add `:en` to `available_locales`.

---

## Changing the design

The design is not approved yet. There are three levels for changing it, from simplest to deepest:

1. **Colours, type, corners and shadows:** `app/assets/tailwind/theme.css`. Changes the site, widget and backoffice at once.
2. **Buttons, fields, cards and notices:** `app/components/ui/*` and `app/form_builders/tailwind_form_builder.rb`. Variants are constants at the top of each component.
3. **Site structure:** each section is a component in `app/components/website/`. The order is in `app/views/website/show.html.erb`.

---

## Features included (v0.1)

**Website and widget**
- Services and prices from the database. Tapping a service opens the booking with that service already chosen.
- Booking steps: service → member (or "anyone") → day → time → details → code → confirmation.
- "Anyone" gives the booking to the member with the least work that day.
- The client's booking page: view, add to calendar (.ics) and cancel up to X hours before.
- Code by SMS, email or both. Autofill on iPhone and Android (`one-time-code`).

**Backoffice** (responsive: bottom tabs on phones, sidebar on desktop)
- Home page with today's bookings, expected revenue and the next booking.
- Daily agenda per member.
- Bookings:
  - list with filters;
  - manual creation (walk-in or by phone);
  - confirm, complete, mark as no-show and cancel.
- Clients: history, no-shows, internal notes and **block a number**.
- Services and categories: CRUD, who does each service, hide without deleting.
- Team:
  - add members (they get an email invitation);
  - roles (owner / barber), agenda colour, deactivate;
  - weekly schedule with breaks;
  - vacations, sick leave, days off and whole-shop closures.
- Settings:
  - shop details;
  - gap between times, minimum notice, maximum days ahead, cancellation deadline and buffer between clients;
  - verification channel.
- Google Calendar per member.

**Permissions** (covered by `spec/requests/admin/permissions_spec.rb`)
- **Owner:** everything.
- **Barber:** their own bookings, schedule and time off.

---

## Configuration

| Variable | What for |
|---|---|
| `DATABASE_URL` | PostgreSQL |
| `SECRET_KEY_BASE` | Production |
| `AR_ENCRYPTION_PRIMARY_KEY`, `AR_ENCRYPTION_DETERMINISTIC_KEY`, `AR_ENCRYPTION_KEY_DERIVATION_SALT` | Encryption of the Google tokens (generate with `bin/rails db:encryption:init`) |
| `SMS_PROVIDER` | `log` (development) or `twilio` |
| `SMS_SENDER_NAME` | Sender name (max. 11 characters) |
| `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_FROM` | If `SMS_PROVIDER=twilio` |
| `GOOGLE_CLIENT_ID`, `GOOGLE_CLIENT_SECRET` | Google Calendar |
| `MAIL_FROM`, `SMTP_*`, `APP_HOST` | Email in production |

### Google Calendar

1. In the Google Cloud Console, create a project and enable the **Google Calendar API**.
2. Set up the OAuth consent screen with the `calendar.events`, `calendar.freebusy`, `openid` and `email` scopes.
3. Create **OAuth client ID** credentials (type "Web application") with the redirect URI `http://localhost:6001/admin/google-calendar/callback` (plus the tunnel's and production's).
4. Put the ID and secret in `docker-compose.yml` and restart.
5. Each member opens the backoffice → **Google Calendar** → **Connect**.

### Another SMS provider (e.g. Intel Telecom)

Create a class in `app/services/messaging/sms_providers.rb` that inherits from `Base` and implements `transmit(to:, body:)`. Then register it in `PROVIDERS` and use `SMS_PROVIDER=intel_tele`.

---

## Suggested next steps

1. Remaining tests from `docs/testing.md`: component specs.
2. **Solid Queue** in production (day-before reminders and expiring holds: see `config/recurring.yml`).
3. Rescheduling a booking (client and team) and a waiting list.
4. Team and gallery photos with Active Storage, instead of `photo_path`.
5. Invisible captcha (Cloudflare Turnstile) on the details step.
6. Confirm service durations and descriptions (prices come from BUK; durations are estimates).
7. Optional deposit or prepayment (MB WAY) for long services.
