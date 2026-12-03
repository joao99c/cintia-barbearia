require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = true
  config.eager_load = false
  config.consider_all_requests_local = true
  config.server_timing = true

  # The cache (rate_limit, Google Calendar) always works. Page fragment caching
  # is off so design changes show up at once; toggle it
  # with `bin/rails dev:cache`.
  config.cache_store = :memory_store
  config.action_controller.perform_caching = Rails.root.join("tmp/caching-dev.txt").exist?

  # Emails are saved in tmp/mails (not sent).
  config.action_mailer.delivery_method = :file
  config.action_mailer.raise_delivery_errors = false
  # Links in SMS and emails. With the Cloudflare tunnel: APP_URL=https://barbershop.example.com
  app_url = URI(ENV["APP_URL"].presence || "http://localhost:#{ENV.fetch('APP_PORT', 6001)}")
  config.action_mailer.default_url_options = { host: app_url.host, port: app_url.port, protocol: app_url.scheme }

  config.active_support.deprecation = :log
  config.active_record.migration_error = :page_load
  config.active_record.verbose_query_logs = true
  config.action_view.annotate_rendered_view_with_filenames = true

  # Docker and Cloudflare tunnel: accept any host in development.
  config.hosts.clear

  # Fail fast on a missing translation (instead of showing "translation missing").
  config.i18n.raise_on_missing_translations = true
end
