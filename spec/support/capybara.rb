# E2E: Capybara + Cuprite (headless Chrome, no chromedriver).
# - Client journeys: phone screen (390×844), the default.
# - Staff journeys: desktop, with the `desktop: true` tag.
# In Docker, Chromium ships in the image (BROWSER_PATH); on GitHub Actions, the runners' Chrome is used.
require "capybara/cuprite"

Capybara.server = :puma, { Silent: true }
Capybara.default_max_wait_time = 5

CUPRITE_OPTIONS = {
  js_errors: true,
  process_timeout: 30,
  timeout: 15,
  browser_options: { "no-sandbox" => nil, "disable-dev-shm-usage" => nil }
}.freeze

RSpec.configure do |config|
  config.before(type: :system) do |example|
    screen = example.metadata[:desktop] ? [ 1280, 800 ] : [ 390, 844 ]
    driven_by :cuprite, screen_size: screen, options: CUPRITE_OPTIONS.deep_dup # Cuprite mutates the hash
  end
end
