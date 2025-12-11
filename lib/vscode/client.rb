# typed: strict
# frozen_string_literal: true

require "net/http"
require "json"
require "uri"

module VSCode
  # Client for calling VS Code API methods from Ruby
  #
  # @example
  #   client = VSCode::Client.new(port: 7658)
  #   client.window.show_information_message("Hello from Ruby!")
  #   client.workspace.open_text_document(uri: "file:///path/to/file.rb")
  class Client
    extend T::Sig

    # @return [String] the VS Code extension URL
    sig { returns(String) }
    attr_reader :url

    # @return [Integer] request timeout in seconds
    sig { returns(Integer) }
    attr_reader :timeout

    # @return [Integer] current request ID
    sig { returns(Integer) }
    attr_reader :request_id

    sig { params(host: String, port: Integer, timeout: Integer).void }
    def initialize(host: "127.0.0.1", port: 7659, timeout: 30)
      @url = T.let("http://#{host}:#{port}", String)
      @timeout = T.let(timeout, Integer)
      @request_id = T.let(0, Integer)
    end

    # Get the window API namespace
    #
    # @return [API::Window] window API
    sig { returns(API::Window) }
    def window
      @window ||= T.let(API::Window.new(self), T.nilable(API::Window))
    end

    # Get the workspace API namespace
    #
    # @return [API::Workspace] workspace API
    sig { returns(API::Workspace) }
    def workspace
      @workspace ||= T.let(API::Workspace.new(self), T.nilable(API::Workspace))
    end

    # Get the commands API namespace
    #
    # @return [API::Commands] commands API
    sig { returns(API::Commands) }
    def commands
      @commands ||= T.let(API::Commands.new(self), T.nilable(API::Commands))
    end

    # Call a VS Code API method
    #
    # @param method_name [String] the method name
    # @param params [Hash] the method parameters
    # @return [Object] the method result
    # @raise [ConnectionError] if connection fails
    # @raise [TimeoutError] if request times out
    # @raise [Error] if VS Code returns an error
    sig { params(method_name: String, params: T::Hash[Symbol, T.untyped]).returns(T.untyped) }
    def call(method_name, params = {})
      @request_id += 1

      request_body = {
        "jsonrpc" => "2.0",
        "method" => method_name,
        "params" => add_context(params),
        "id" => @request_id
      }

      VSCode.logger.debug("Calling VS Code method: #{method_name}")

      response = send_request(request_body)

      if response.key?("error")
        error = response["error"]
        raise Error, "VS Code error: #{error['message']} (code: #{error['code']})"
      end

      response["result"]
    rescue Errno::ECONNREFUSED, Errno::EHOSTUNREACH => e
      raise ConnectionError, "Failed to connect to VS Code extension: #{e.message}"
    rescue Net::OpenTimeout, Net::ReadTimeout => e
      raise TimeoutError, "Request to VS Code timed out: #{e.message}"
    end

    private

    sig { params(request_body: T::Hash[String, T.untyped]).returns(T::Hash[String, T.untyped]) }
    def send_request(request_body)
      uri = URI.parse(@url)
      http = Net::HTTP.new(uri.host, uri.port)
      http.open_timeout = @timeout
      http.read_timeout = @timeout

      request = Net::HTTP::Post.new("/", { "Content-Type" => "application/json" })
      request.body = JSON.generate(request_body)

      response = http.request(request)

      unless response.is_a?(Net::HTTPSuccess)
        raise ConnectionError, "HTTP error: #{response.code} #{response.message}"
      end

      JSON.parse(response.body)
    rescue JSON::ParserError => e
      raise Error, "Failed to parse VS Code response: #{e.message}"
    end

    sig { params(params: T::Hash[Symbol, T.untyped]).returns(T::Hash[String, T.untyped]) }
    def add_context(params)
      # Convert symbol keys to strings
      string_params = params.transform_keys(&:to_string)

      # Add JSON-LD context
      string_params["@context"] = {
        "@vocab" => "https://vscode-api.org/vocab#"
      }

      string_params
    end
  end
end
