# typed: strict
# frozen_string_literal: true

module VSCode
  module Server
    # Routes JSON-RPC methods to registered handlers
    class Router
      extend T::Sig

      class MethodNotFoundError < Error; end

      # @return [Hash<String, Proc>] registered method handlers
      sig { returns(T::Hash[String, T.untyped]) }
      attr_reader :handlers

      sig { void }
      def initialize
        @handlers = T.let({}, T::Hash[String, T.untyped])
      end

      # Register a handler class
      #
      # @param handler_class [Class<Handler>] the handler class
      # @return [void]
      sig { params(handler_class: T.class_of(Handler)).void }
      def register_handler(handler_class)
        # Register event handlers
        handler_class.event_handlers.each do |event_name, handler|
          register_method("event.#{event_name}", handler)
        end

        # Register command handlers
        handler_class.command_handlers.each do |command_name, handler|
          register_method("command.#{command_name}", handler)
        end

        # Register custom method handlers
        handler_class.method_handlers.each do |method_name, handler|
          register_method(method_name, handler)
        end

        VSCode.logger.info("Registered handler: #{handler_class.name}")
      end

      # Register a method handler
      #
      # @param method_name [String] the method name
      # @param handler [Proc] the handler proc
      # @return [void]
      sig { params(method_name: String, handler: T.untyped).void }
      def register_method(method_name, handler)
        if @handlers.key?(method_name)
          VSCode.logger.warn("Overwriting existing handler for method: #{method_name}")
        end

        @handlers[method_name] = handler
        VSCode.logger.debug("Registered method: #{method_name}")
      end

      # Route a method call to its handler
      #
      # @param method_name [String] the method name
      # @param params [Hash, Array, nil] the method parameters
      # @return [Object] the method result
      # @raise [MethodNotFoundError] if method is not found
      sig { params(method_name: String, params: T.untyped).returns(T.untyped) }
      def route(method_name, params)
        handler = @handlers[method_name]

        raise MethodNotFoundError, "Method not found: #{method_name}" if handler.nil?

        VSCode.logger.debug("Routing method: #{method_name}")

        # Call handler with appropriate parameters
        if params.is_a?(Hash)
          # Convert string keys to symbols for Ruby convention
          symbolized_params = params.transform_keys(&:to_sym)
          handler.call(symbolized_params)
        elsif params.is_a?(Array)
          handler.call(params)
        else
          handler.call
        end
      rescue StandardError => e
        VSCode.logger.error("Error in handler for #{method_name}: #{e.message}")
        raise
      end

      # Check if a method is registered
      #
      # @param method_name [String] the method name
      # @return [Boolean] true if registered
      sig { params(method_name: String).returns(T::Boolean) }
      def method_registered?(method_name)
        @handlers.key?(method_name)
      end

      # Get all registered method names
      #
      # @return [Array<String>] method names
      sig { returns(T::Array[String]) }
      def registered_methods
        @handlers.keys
      end

      # Unregister a method
      #
      # @param method_name [String] the method name
      # @return [void]
      sig { params(method_name: String).void }
      def unregister_method(method_name)
        @handlers.delete(method_name)
        VSCode.logger.debug("Unregistered method: #{method_name}")
      end

      # Clear all registered handlers
      #
      # @return [void]
      sig { void }
      def clear
        @handlers.clear
        VSCode.logger.info("Cleared all registered handlers")
      end
    end
  end
end
