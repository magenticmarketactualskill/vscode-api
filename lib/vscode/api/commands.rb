# typed: strict
# frozen_string_literal: true

module VSCode
  module API
    # VS Code Commands API
    #
    # Provides methods for executing VS Code commands.
    class Commands
      extend T::Sig

      # @return [Client] the VS Code client
      sig { returns(Client) }
      attr_reader :client

      sig { params(client: Client).void }
      def initialize(client)
        @client = T.let(client, Client)
      end

      # Execute a VS Code command
      #
      # @param command [String] the command ID
      # @param args [Array] optional command arguments
      # @return [Object] the command result
      sig { params(command: String, args: T::Array[T.untyped]).returns(T.untyped) }
      def execute_command(command, *args)
        client.call("commands.executeCommand", {
          command: command,
          arguments: args
        })
      end

      # Get all available commands
      #
      # @return [Array<String>] the command IDs
      sig { returns(T::Array[String]) }
      def get_commands
        result = client.call("commands.getCommands", {})
        result.is_a?(Array) ? result : []
      end
    end
  end
end
