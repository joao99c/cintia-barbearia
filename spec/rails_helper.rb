require "spec_helper"

# In Docker the environment is "development": force "test" so fixtures never
# touch the development database (loading them wipes the tables).
ENV["RAILS_ENV"] = "test"
ENV["SMS_PROVIDER"] = "test"

require_relative "../config/environment"
abort("Specs only run with RAILS_ENV=test.") unless Rails.env.test?
require "rspec/rails"

Rails.root.glob("spec/support/**/*.rb").sort.each { |file| require file }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => error
  abort error.to_s.strip
end

RSpec.configure do |config|
  # Base world (spec/fixtures): the shop, two members, services and opening hours.
  config.fixture_paths = [ Rails.root.join("spec/fixtures") ]
  config.global_fixtures = :all
  config.use_transactional_fixtures = true

  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  # Service specs (spec/services) use the same helpers as model and job specs.
  config.define_derived_metadata(file_path: %r{/spec/services/}) { |metadata| metadata[:type] ||= :service }
  config.include RSpec::Rails::RailsExampleGroup, type: :service
  config.include ActiveJob::TestHelper, type: :service
  config.include ActiveJob::TestHelper, type: :job

  # Business.current is cached in Current: reset it between examples.
  config.before { Current.reset }
end
