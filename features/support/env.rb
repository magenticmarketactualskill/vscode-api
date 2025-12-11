# frozen_string_literal: true

require "simplecov"
SimpleCov.start

require "vscode-api"
require "webmock/cucumber"

# Configure logger to be quiet during tests
VSCode.configuration.logger.level = Logger::FATAL

# Reset configuration before each scenario
Before do
  VSCode.reset_configuration!
  WebMock.reset!
end
