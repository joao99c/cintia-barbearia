require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = true
  config.eager_load = false
  config.consider_all_requests_local = true
  config.server_timing = true

  # A cache (rate_limit, Google Calendar) funciona sempre. A cache de fragmentos das
  # páginas fica desligada para as mudanças de design aparecerem logo; liga-se e
  # desliga-se com `bin/rails dev:cache`.
  config.cache_store = :memory_store
  config.action_controller.perform_caching = Rails.root.join("tmp/caching-dev.txt").exist?

  # Os emails ficam guardados em tmp/mails (não são enviados).
  config.action_mailer.delivery_method = :file
  config.action_mailer.raise_delivery_errors = false
  # Links nos SMS e emails. Com o túnel Cloudflare: APP_URL=https://barbearia.o-seu-dominio.pt
  app_url = URI(ENV["APP_URL"].presence || "http://localhost:#{ENV.fetch('APP_PORT', 6001)}")
  config.action_mailer.default_url_options = { host: app_url.host, port: app_url.port, protocol: app_url.scheme }

  config.active_support.deprecation = :log
  config.active_record.migration_error = :page_load
  config.active_record.verbose_query_logs = true
  config.action_view.annotate_rendered_view_with_filenames = true

  # Docker e túnel Cloudflare: aceitar qualquer host em desenvolvimento.
  config.hosts.clear

  # Falha logo se faltar uma tradução (em vez de mostrar "translation missing").
  config.i18n.raise_on_missing_translations = true
end
