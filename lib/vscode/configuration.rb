# typed: strict
# frozen_string_literal: true

require "logger"

module VSCode
  # Configuration for the vscode-api gem
  class Configuration
    extend T::Sig

    # @return [Symbol] mode of operation (:local, :docker, :remote)
    sig { returns(Symbol) }
    attr_accessor :mode

    # @return [Integer] port for the server
    sig { returns(Integer) }
    attr_accessor :port

    # @return [String] host for the server
    sig { returns(String) }
    attr_accessor :host

    # @return [Symbol] transport type (:http, :websocket)
    sig { returns(Symbol) }
    attr_accessor :transport

    # @return [Symbol] validation level (:strict, :warn, :off)
    sig { returns(Symbol) }
    attr_accessor :validation

    # @return [Logger] logger instance
    sig { returns(Logger) }
    attr_accessor :logger

    # @return [Integer] connection timeout in seconds
    sig { returns(Integer) }
    attr_accessor :timeout

    # @return [Integer] maximum number of reconnection attempts
    sig { returns(Integer) }
    attr_accessor :max_reconnect_attempts

    # @return [Float] base delay for exponential backoff
    sig { returns(Float) }
    attr_accessor :reconnect_base_delay

    # @return [Array<Class>] handler classes to register
    sig { returns(T::Array[T.class_of(Handler)]) }
    attr_accessor :handlers

    # @return [String, nil] API key for remote authentication
    sig { returns(T.nilable(String)) }
    attr_accessor :api_key

    # @return [String, nil] remote URL for remote mode
    sig { returns(T.nilable(String)) }
    attr_accessor :remote_url

    # @return [Boolean] whether to enable TLS
    sig { returns(T::Boolean) }
    attr_accessor :tls_enabled

    # @return [String, nil] path to TLS certificate
    sig { returns(T.nilable(String)) }
    attr_accessor :tls_cert_path

    # @return [String, nil] path to TLS key
    sig { returns(T.nilable(String)) }
    attr_accessor :tls_key_path

    sig { void }
    def initialize
      @mode = T.let(:local, Symbol)
      @port = T.let(7658, Integer)
      @host = T.let("127.0.0.1", String)
      @transport = T.let(:http, Symbol)
      @validation = T.let(:strict, Symbol)
      @logger = T.let(Logger.new($stdout), Logger)
      @timeout = T.let(30, Integer)
      @max_reconnect_attempts = T.let(10, Integer)
      @reconnect_base_delay = T.let(1.0, Float)
      @handlers = T.let([], T::Array[T.class_of(Handler)])
      @api_key = T.let(nil, T.nilable(String))
      @remote_url = T.let(nil, T.nilable(String))
      @tls_enabled = T.let(false, T::Boolean)
      @tls_cert_path = T.let(nil, T.nilable(String))
      @tls_key_path = T.let(nil, T.nilable(String))

      setup_logger
    end

    # Validate the configuration
    #
    # @raise [ConfigurationError] if configuration is invalid
    # @return [void]
    sig { void }
    def validate!
      validate_mode!
      validate_port!
      validate_transport!
      validate_validation_level!
      validate_remote_config! if mode == :remote
    end

    private

    sig { void }
    def setup_logger
      @logger.level = Logger::INFO
      @logger.formatter = proc do |severity, datetime, _progname, msg|
        "[#{datetime.strftime('%Y-%m-%d %H:%M:%S')}] #{severity}: #{msg}\n"
      end
    end

    sig { void }
    def validate_mode!
      unless %i[local docker remote].include?(mode)
        raise ConfigurationError, "Invalid mode: #{mode}. Must be :local, :docker, or :remote"
      end
    end

    sig { void }
    def validate_port!
      unless port.is_a?(Integer) && port.positive? && port <= 65_535
        raise ConfigurationError, "Invalid port: #{port}. Must be between 1 and 65535"
      end
    end

    sig { void }
    def validate_transport!
      unless %i[http websocket].include?(transport)
        raise ConfigurationError, "Invalid transport: #{transport}. Must be :http or :websocket"
      end
    end

    sig { void }
    def validate_validation_level!
      unless %i[strict warn off].include?(validation)
        raise ConfigurationError, "Invalid validation level: #{validation}. Must be :strict, :warn, or :off"
      end
    end

    sig { void }
    def validate_remote_config!
      if remote_url.nil? || remote_url.empty?
        raise ConfigurationError, "remote_url must be set when mode is :remote"
      end

      unless remote_url.start_with?("http://", "https://")
        raise ConfigurationError, "remote_url must start with http:// or https://"
      end
    end
  end
end
