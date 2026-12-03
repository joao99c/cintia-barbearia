require "spec_helper"

# No Docker o ambiente é "development": forçamos "test" para as fixtures nunca
# tocarem na base de dados de desenvolvimento (carregá-las apaga as tabelas).
ENV["RAILS_ENV"] = "test"
ENV["SMS_PROVIDER"] = "test"

require_relative "../config/environment"
abort("Os specs só correm em RAILS_ENV=test.") unless Rails.env.test?
require "rspec/rails"

Rails.root.glob("spec/support/**/*.rb").sort.each { |file| require file }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => error
  abort error.to_s.strip
end

RSpec.configure do |config|
  # Mundo base (spec/fixtures): a barbearia, dois colaboradores, serviços e horários.
  config.fixture_paths = [ Rails.root.join("spec/fixtures") ]
  config.global_fixtures = :all
  config.use_transactional_fixtures = true

  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  # Os specs de serviços (spec/services) usam as mesmas ajudas que os de modelos e jobs.
  config.define_derived_metadata(file_path: %r{/spec/services/}) { |metadata| metadata[:type] ||= :service }
  config.include RSpec::Rails::RailsExampleGroup, type: :service
  config.include ActiveJob::TestHelper, type: :service
  config.include ActiveJob::TestHelper, type: :job

  # Business.current fica guardado em Current: limpar entre exemplos.
  config.before { Current.reset }
end
