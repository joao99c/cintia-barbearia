# General RSpec configuration (no Rails). See also spec/rails_helper.rb and docs/testing.md.
unless ENV["COVERAGE"] == "false"
  require "simplecov"
  SimpleCov.start "rails" do
    enable_coverage :branch
    group "Services", "app/services"
    group "Components", "app/components"
    skip "/spec/"
  end
end

# Coverage guard: the full suite must cover at least this share of lines, or rspec fails.
MINIMUM_LINE_COVERAGE = 90

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.filter_run_when_matching :focus
  config.example_status_persistence_file_path = "tmp/rspec_examples.txt"
  config.disable_monkey_patching!
  config.default_formatter = "doc" if config.files_to_run.one?
  config.order = :random
  Kernel.srand config.seed

  # The guard only applies to a full run (every spec file, no filters): a single folder
  # or example covers less code on purpose.
  config.before(:suite) do
    next unless defined?(SimpleCov)

    world = RSpec.world
    every_file = config.files_to_run.size == Dir[File.join(__dir__, "**/*_spec.rb")].size
    every_example = world.example_count(world.example_groups) ==
                    world.example_groups.sum { |group| group.descendants.sum { |child| child.examples.size } }
    SimpleCov.minimum_coverage(line: MINIMUM_LINE_COVERAGE) if every_file && every_example
  end
end
