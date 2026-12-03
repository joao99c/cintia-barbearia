# No HTTP request leaves the tests. localhost stays open for Capybara and Chrome.
require "webmock/rspec"

WebMock.disable_net_connect!(allow_localhost: true)
