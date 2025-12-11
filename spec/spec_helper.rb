# frozen_string_literal: true

require "simplecov"
SimpleCov.start do
  add_filter "/spec/"
  add_filter "/features/"
end

require "vscode-api"
require "webmock/rspec"

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  # Reset configuration before each test
  config.before do
    VSCode.reset_configuration!
    VSCode.configuration.logger.level = Logger::FATAL
  end

  # Disable external HTTP requests
  config.before do
    WebMock.disable_net_connect!(allow_localhost: false)
  end
end
