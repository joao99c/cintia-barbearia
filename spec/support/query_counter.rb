# Counts the SQL queries in a block (excluding schema and transaction queries).
#   expect(count_queries { get path }).to be <= 12
module QueryCounter
  IGNORED = %w[SCHEMA TRANSACTION].freeze

  def count_queries(&block)
    count = 0
    counter = ->(*, payload) { count += 1 unless IGNORED.include?(payload[:name]) || payload[:cached] }
    ActiveSupport::Notifications.subscribed(counter, "sql.active_record", &block)
    count
  end
end

RSpec.configure do |config|
  config.include QueryCounter
end
