# typed: strict
# frozen_string_literal: true

module VSCode
  module Server
    # Base class for JSON-RPC-LD servers
    #
    # Implements the JSON-RPC 2.0 protocol with JSON-LD extensions and SHACL validation.
    class Base
      extend T::Sig

      # @return [Configuration] the configuration
      sig { returns(Configuration) }
      attr_reader :config

      # @return [Router] the method router
      sig { returns(Router) }
      attr_reader :router

      # @return [Validation::SHACL] the validator
      sig { returns(Validation::SHACL) }
      attr_reader :validator

      sig { params(config: Configuration).void }
      def initialize(config = VSCode.configuration)
        @config = T.let(config, Configuration)
        @router = T.let(Router.new, Router)
        @validator = T.let(Validation::SHACL.new, Validation::SHACL)
        @running = T.let(false, T::Boolean)

        setup_handlers
      end

      # Start the server
      #
      # @return [void]
      sig { void }
      def start
        raise Error, "Server is already running" if @running

        config.validate!
        @running = true

        VSCode.logger.info("Starting vscode-api server on #{config.host}:#{config.port}")
        VSCode.logger.info("Mode: #{config.mode}, Transport: #{config.transport}")

        start_server
      end

      # Stop the server
      #
      # @return [void]
      sig { void }
      def stop
        return unless @running

        VSCode.logger.info("Stopping vscode-api server")
        @running = false
        stop_server
      end

      # Check if server is running
      #
      # @return [Boolean] true if running
      sig { returns(T::Boolean) }
      def running?
        @running
      end

      # Handle a JSON-RPC request
      #
      # @param request_data [Hash] the JSON-RPC request
      # @return [Hash] the JSON-RPC response
      sig { params(request_data: T::Hash[String, T.untyped]).returns(T::Hash[String, T.untyped]) }
      def handle_request(request_data)
        # Validate JSON-RPC structure
        unless valid_jsonrpc_request?(request_data)
          return error_response(nil, -32600, "Invalid Request", "Not a valid JSON-RPC 2.0 request")
        end

        method_name = request_data["method"]
        params = request_data["params"] || {}
        request_id = request_data["id"]

        # Validate params against SHACL shape
        if config.validation != :off && params.is_a?(Hash)
          validation_result = validator.validate_params(method_name, params)

          unless validation_result[:valid]
            return error_response(
              request_id,
              -32602,
              "Invalid params",
              validation_result[:errors]
            )
          end
        end

        # Route to handler
        begin
          result = router.route(method_name, params)

          # Validate result against SHACL shape
          if config.validation != :off && result.is_a?(Hash)
            validation_result = validator.validate_result(method_name, result)

            unless validation_result[:valid]
              return error_response(
                request_id,
                -32603,
                "Internal error",
                "Result validation failed: #{validation_result[:errors]}"
              )
            end
          end

          success_response(request_id, result)
        rescue Router::MethodNotFoundError => e
          error_response(request_id, -32601, "Method not found", e.message)
        rescue StandardError => e
          VSCode.logger.error("Error handling request: #{e.message}")
          VSCode.logger.error(e.backtrace.join("\n"))
          error_response(request_id, -32603, "Internal error", e.message)
        end
      end

      private

      sig { void }
      def setup_handlers
        config.handlers.each do |handler_class|
          router.register_handler(handler_class)
        end
      end

      sig { void }
      def start_server
        raise NotImplementedError, "Subclasses must implement #start_server"
      end

      sig { void }
      def stop_server
        raise NotImplementedError, "Subclasses must implement #stop_server"
      end

      sig { params(request_data: T::Hash[String, T.untyped]).returns(T::Boolean) }
      def valid_jsonrpc_request?(request_data)
        request_data.is_a?(Hash) &&
          request_data["jsonrpc"] == "2.0" &&
          request_data.key?("method") &&
          request_data["method"].is_a?(String)
      end

      sig do
        params(
          id: T.nilable(T.any(String, Integer)),
          result: T.untyped
        ).returns(T::Hash[String, T.untyped])
      end
      def success_response(id, result)
        {
          "jsonrpc" => "2.0",
          "result" => result,
          "id" => id
        }
      end

      sig do
        params(
          id: T.nilable(T.any(String, Integer)),
          code: Integer,
          message: String,
          data: T.untyped
        ).returns(T::Hash[String, T.untyped])
      end
      def error_response(id, code, message, data = nil)
        response = {
          "jsonrpc" => "2.0",
          "error" => {
            "code" => code,
            "message" => message
          },
          "id" => id
        }

        response["error"]["data"] = data unless data.nil?
        response
      end
    end
  end
end
