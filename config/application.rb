require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_view/railtie"
require "action_cable/engine"
require "rails/test_unit/railtie"

Bundler.require(*Rails.groups)

module Barbearia
  class Application < Rails::Application
    config.load_defaults 8.0

    config.autoload_lib(ignore: %w[assets tasks])

    # A single business, in Portugal.
    config.time_zone = "Lisbon"
    # European Portuguese. Anything missing from our files falls back to "pt" from the rails-i18n gem.
    config.i18n.available_locales = [ :"pt-PT", :pt ]
    config.i18n.default_locale = :"pt-PT"
    config.i18n.fallbacks = { "pt-PT": :pt }

    # Background jobs: switch to Solid Queue in production (see README).
    config.active_job.queue_adapter = :async

    # Encryption keys for the Google Calendar tokens (set them in production!).
    # strict_loading (e.g. Service#staff_for_availability) only logs when an
    # association is loaded one by one: it detects N+1 without breaking pages.
    config.active_record.action_on_strict_loading_violation = :log

    config.active_record.encryption.primary_key = ENV.fetch("AR_ENCRYPTION_PRIMARY_KEY", "dev-primary-key-change-me-0000000000000")
    config.active_record.encryption.deterministic_key = ENV.fetch("AR_ENCRYPTION_DETERMINISTIC_KEY", "dev-deterministic-key-change-me-00000")
    config.active_record.encryption.key_derivation_salt = ENV.fetch("AR_ENCRYPTION_KEY_DERIVATION_SALT", "dev-key-derivation-salt-change-me-0000")

    config.generators do |g|
      g.test_framework :test_unit
      g.helper false
    end
  end
end
