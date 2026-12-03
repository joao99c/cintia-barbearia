source "https://rubygems.org"

ruby "~> 3.3"

# Framework
gem "rails", "~> 8.0"
gem "pg", "~> 1.5"
gem "puma", ">= 6.0"
gem "bootsnap", require: false
gem "tzinfo-data", platforms: %i[windows jruby]

# Front-end (sem Node): Propshaft + importmap + Hotwire + Tailwind 4
gem "propshaft"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "tailwindcss-rails", "~> 4.0"

# Componentes de interface
gem "rails-i18n", "~> 8.0" # traduções do Rails (erros, datas, números) para pt
gem "view_component", "~> 4.0"

# Autenticação (has_secure_password)
gem "bcrypt", "~> 3.1"

# Google Calendar
gem "google-apis-calendar_v3", "~> 0.40"
gem "googleauth", "~> 1.11"

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "brakeman", require: false              # segurança: bin/brakeman
  gem "rubocop-rails-omakase", require: false # estilo: bin/rubocop
  gem "i18n-tasks", "~> 1.0", require: false  # traduções: bundle exec i18n-tasks missing
  gem "rspec-rails", "~> 8.0"                 # testes: bundle exec rspec (ver docs/testes.md)
end

group :test do
  gem "capybara"                # E2E (spec/system)
  gem "cuprite"                 # Chrome headless para o Capybara, sem chromedriver
  gem "webmock"                 # nenhum pedido HTTP real nos testes
  gem "simplecov", require: false
end

group :development do
  gem "web-console"
end
