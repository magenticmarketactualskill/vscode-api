# typed: strict
# frozen_string_literal: true

require "zeitwerk"
require "sorbet-runtime"
require "json/ld"
require "shacl"
require "async"
require "async/http"
require "async/websocket"

# Main namespace for the vscode-api gem
module VSCode
  class Error < StandardError; end
  class ValidationError < Error; end
  class ConnectionError < Error; end
  class TimeoutError < Error; end
  class ConfigurationError < Error; end

  class << self
    extend T::Sig

    # Configure the vscode-api gem
    #
    # @yield [Configuration] configuration object
    # @return [Configuration] the configuration
    sig { params(block: T.proc.params(config: Configuration).void).returns(Configuration) }
    def configure(&block)
      block.call(configuration)
      configuration
    end

    # Get the current configuration
    #
    # @return [Configuration] the configuration
    sig { returns(Configuration) }
    def configuration
      @configuration ||= T.let(Configuration.new, T.nilable(Configuration))
    end

    # Reset configuration to defaults
    #
    # @return [Configuration] new configuration
    sig { returns(Configuration) }
    def reset_configuration!
      @configuration = Configuration.new
    end

    # Get the logger instance
    #
    # @return [Logger] the logger
    sig { returns(Logger) }
    def logger
      configuration.logger
    end
  end
end

# Set up Zeitwerk autoloader
loader = Zeitwerk::Loader.for_gem
loader.inflector.inflect(
  "vscode" => "VSCode",
  "shacl" => "SHACL",
  "jsonrpc" => "JSONRPC",
  "http" => "HTTP",
  "api" => "API"
)
loader.setup
