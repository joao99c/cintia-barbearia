# E2E: Capybara + Cuprite (Chrome headless, sem chromedriver).
# - Percursos de cliente: ecrã de telemóvel (390×844), o padrão.
# - Percursos da gestão: `driven_by` desktop com a etiqueta `desktop: true`.
# No Docker, o Chromium vem na imagem (BROWSER_PATH); no GitHub Actions, usa o Chrome dos runners.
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
    driven_by :cuprite, screen_size: screen, options: CUPRITE_OPTIONS.deep_dup # o Cuprite altera o hash
  end
end
