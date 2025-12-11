# typed: strict
# frozen_string_literal: true

module VSCode
  # Base class for VS Code API handlers
  #
  # Handlers can register callbacks for VS Code events, commands, and custom RPC methods.
  #
  # @example
  #   class MyHandler < VSCode::Handler
  #     on_event "workspace.didSaveTextDocument" do |params|
  #       document = params[:document]
  #       puts "Document saved: #{document[:uri]}"
  #     end
  #
  #     on_command "myExtension.doSomething" do |args|
  #       { success: true, message: "Done!" }
  #     end
  #
  #     on_method "custom.method" do |params|
  #       # Handle custom RPC method
  #       { result: "custom response" }
  #     end
  #   end
  class Handler
    extend T::Sig
    extend T::Helpers

    abstract!

    class << self
      extend T::Sig

      # Register an event handler
      #
      # @param event_name [String] the name of the VS Code event
      # @yield [Hash] the event parameters
      # @return [void]
      sig { params(event_name: String, block: T.proc.params(params: T::Hash[Symbol, T.untyped]).void).void }
      def on_event(event_name, &block)
        event_handlers[event_name] = block
      end

      # Register a command handler
      #
      # @param command_name [String] the name of the VS Code command
      # @yield [Array] the command arguments
      # @return [Hash, nil] the command result
      sig do
        params(
          command_name: String,
          block: T.proc.params(args: T::Array[T.untyped]).returns(T.nilable(T::Hash[Symbol, T.untyped]))
        ).void
      end
      def on_command(command_name, &block)
        command_handlers[command_name] = block
      end

      # Register a custom RPC method handler
      #
      # @param method_name [String] the name of the RPC method
      # @yield [Hash] the method parameters
      # @return [Hash] the method result
      sig do
        params(
          method_name: String,
          block: T.proc.params(params: T::Hash[Symbol, T.untyped]).returns(T::Hash[Symbol, T.untyped])
        ).void
      end
      def on_method(method_name, &block)
        method_handlers[method_name] = block
      end

      # Get all registered event handlers
      #
      # @return [Hash<String, Proc>] event handlers
      sig { returns(T::Hash[String, T.proc.params(params: T::Hash[Symbol, T.untyped]).void]) }
      def event_handlers
        @event_handlers ||= T.let({}, T.nilable(T::Hash[String, T.proc.params(params: T::Hash[Symbol, T.untyped]).void]))
      end

      # Get all registered command handlers
      #
      # @return [Hash<String, Proc>] command handlers
      sig do
        returns(
          T::Hash[String, T.proc.params(args: T::Array[T.untyped]).returns(T.nilable(T::Hash[Symbol, T.untyped]))]
        )
      end
      def command_handlers
        @command_handlers ||= T.let(
          {},
          T.nilable(T::Hash[String, T.proc.params(args: T::Array[T.untyped]).returns(T.nilable(T::Hash[Symbol, T.untyped]))])
        )
      end

      # Get all registered method handlers
      #
      # @return [Hash<String, Proc>] method handlers
      sig do
        returns(
          T::Hash[String, T.proc.params(params: T::Hash[Symbol, T.untyped]).returns(T::Hash[Symbol, T.untyped])]
        )
      end
      def method_handlers
        @method_handlers ||= T.let(
          {},
          T.nilable(T::Hash[String, T.proc.params(params: T::Hash[Symbol, T.untyped]).returns(T::Hash[Symbol, T.untyped])])
        )
      end

      # Get all handlers (events, commands, and methods)
      #
      # @return [Hash<Symbol, Hash>] all handlers
      sig { returns(T::Hash[Symbol, T::Hash[String, T.untyped]]) }
      def all_handlers
        {
          events: event_handlers,
          commands: command_handlers,
          methods: method_handlers
        }
      end
    end
  end
end
