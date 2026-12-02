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

    # Uma única empresa, em Portugal.
    config.time_zone = "Lisbon"
    # Português de Portugal. O que não estiver nos nossos ficheiros vem do "pt" da gem rails-i18n.
    config.i18n.available_locales = [ :"pt-PT", :pt ]
    config.i18n.default_locale = :"pt-PT"
    config.i18n.fallbacks = { "pt-PT": :pt }

    # Tarefas em segundo plano: em produção trocar por Solid Queue (ver README).
    config.active_job.queue_adapter = :async

    # Chaves de cifra dos tokens do Google Calendar (definir em produção!).
    # strict_loading (ex.: Service#staff_for_availability) só escreve no log quando uma
    # associação é carregada uma a uma: serve para detetar N+1 sem partir páginas.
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
