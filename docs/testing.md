# Testing strategy

**Decisions:** RSpec · fixtures · E2E with Capybara (system specs). Everything lives inside the Rails project and runs in the same `bundle exec rspec`.

Pyramid: many fast tests where the risk is (free times, overlaps, SMS codes, permissions) and few tests in a real browser, only for the journeys that must not break.

## Spec types

| Folder | Type | What it tests in this app | How many |
|---|---|---|---|
| `spec/models` | model | Validations, the booking state machine (`Booking::TRANSITIONS`), scopes (`occupying`, `on_day`), `PhoneNumber`, `WeeklySchedule`, `OpeningHours#grouped` | 30–40 |
| `spec/services` | (none) | `Availability::Calculator` / `Query` / `OpenDays`, `Bookings::Reserve` / `Transition`, `Verification::Issue` / `Check`, `BookingEvents` and subscribers | 30–40 |
| `spec/helpers` | helper | `day_label`, `format_duration`, `opening_days_label`, `responsive_image_tag` | ~8 |
| `spec/components` | component | `Widget::SlotPickerComponent`, `Admin::BookingRowComponent` (buttons per status), `Admin::ShellComponent` (owner vs barber), site sections | ~15 |
| `spec/requests` | request | The widget flow request by request, sign-in and permissions, `rate_limit`, cancellation link, `.ics`, backoffice CRUD, query count of the times page | 20–30 |
| `spec/mailers` | mailer | Subject, content and links of `BookingMailer` and `PasswordsMailer` | ~6 |
| `spec/jobs` | job | `BookingReminderJob` without duplicates, `BookingMessageJob`, `CalendarSyncJob` with a fake gateway | ~6 |
| `spec/services/messaging`, `spec/services/calendars` | (none) | External adapters (Twilio, Intel Tele, Google): request format and errors, with WebMock | ~8 |
| `spec/system` | system | **E2E** in a real Chrome (Capybara + Cuprite), see below | 4–5 |

Controllers are tested through request specs, not controller specs (current RSpec and Rails recommendation).

## E2E (system specs with Capybara)

- **Driver:** Cuprite (headless Chrome over CDP, no chromedriver). In the development Docker image, Chromium is installed in the image; on GitHub Actions, the runners' Chrome is used.
- **Journeys** (all written):
  1. `online_booking_spec`: the client opens the site on a phone (390×844), taps the book button, picks a service, member, day and time, fills in their details, gets the code and sees the confirmation. A wrong code shows a warning; the right one confirms.
  2. `client_cancellation_spec`: the client opens the booking link and cancels; the time becomes free again. With less than 24 hours to go, online cancellation is not offered.
  3. `admin_complete_booking_spec`: a barber signs in (desktop), sees the booking in the agenda and marks it as completed.
  4. `admin_walk_in_booking_spec`: the owner creates a walk-in booking for another member.
- Client journeys run in a phone viewport; staff journeys on desktop (`desktop: true`).
- UI texts are looked up with `I18n.t(...)` and fixture values, never written out in Portuguese in the spec.

## Test data: fixtures

- `spec/fixtures/*.yml` hold the "base world", loaded in every spec (`config.global_fixtures = :all`):
  - the shop (`businesses(:shop)`), `cintia` (owner) and `rui` (barber);
  - two categories (`hair`, `beard`) and four services with known durations (`haircut`, `hair_designs`, `beard`, `hot_towel_shave`);
  - weekly schedule from Tuesday to Saturday, 9h–21h.
- Fixture bookings exist only for fixed states (`confirmed`, `pending` with a temporary hold, `cancelled`). The bookings each spec needs are created with the helpers in `spec/support/booking_helpers.rb` (e.g. `book(:haircut, at: "2026-12-05 10:00", with: users(:cintia))`).
- Fixture keys are English; displayed values (names, service names) are the shop's Portuguese content.
- `use_transactional_fixtures = true`, also in system specs (Capybara's server shares the database connection).
- Google connections stay out of fixtures (encrypted tokens): specs that need them create them.

## Rules

- **No network:** `WebMock.disable_net_connect!(allow_localhost: true)` (localhost stays open for Capybara and Chrome).
- **Fake SMS:** `SMS_PROVIDER=test` uses a provider that keeps messages in a list (`Messaging::SmsProviders::Test.deliveries`), the way `ActionMailer` does with emails. Specs read the sent code from there.
- **Controlled time:** every spec runs at Tuesday 1/12/2026 09:00 Lisbon (`spec/support/clock.rb`); `travel_to` for anything else, with cases for daylight saving changes (last Sunday of March and October) and the Lisbon time zone.
- **Real PostgreSQL:** the constraint that prevents overlapping bookings lives in the database and is tested there (`ActiveRecord::ExclusionViolation`).
- **Query count:** a limit on the times page, so the optimization (18 → 11 queries) doesn't regress.
- **Fixed bug = spec first:** reproduce the bug in a failing spec, then fix it. New features: specs first for the business logic.
- **Everything in English:** descriptions, comments and file names, e.g. `it "does not allow booking the same time twice"`.
- **Coverage guard:** a full `rspec` run fails if line coverage drops below 90 % (`MINIMUM_LINE_COVERAGE` in `spec/spec_helper.rb`). Runs of a single folder, file or example are not checked. Branch coverage is reported but not enforced. SimpleCov report in `coverage/`.

## Outside automated tests

- Real SMS and Google: manual tests on the production server (launch checklist, section 5).
- Visual regression: once the design is approved.
- Load tests: not justified with two team members.

## Gems

`rspec-rails`, `capybara`, `cuprite`, `webmock`, `simplecov` (`test` group; `rspec-rails` also in `development` for the generators).

## Commands

```bash
docker compose exec -e RAILS_ENV=test web bundle exec rspec                       # everything
docker compose exec -e RAILS_ENV=test web bundle exec rspec spec/services         # one folder
docker compose exec -e RAILS_ENV=test web bundle exec rspec --exclude-pattern "spec/system/**/*_spec.rb"   # no browser
docker compose exec web bin/checks                                                # same as CI
```

## CI

- **Specs and translations** job: every spec except `spec/system`, plus `i18n-tasks missing`.
- **E2E** job: `spec/system` with Chrome (adds 1–2 minutes per push). On failure, it uploads the screenshots from `tmp/capybara` as an artifact.
- Each CI job runs only part of the suite, so the coverage guard applies to `bin/checks` (and any full local run), not to CI.
- The workflow is currently **disabled** on GitHub (`gh workflow enable ci.yml` to turn it back on). Meanwhile, the overcommit pre-push hook (`.overcommit.yml`) runs the whole pipeline locally, coverage guard included, before every push.
