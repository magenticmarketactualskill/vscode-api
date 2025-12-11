# typed: strict
# frozen_string_literal: true

module VSCode
  module API
    # VS Code Workspace API
    #
    # Provides methods for interacting with the VS Code workspace, including opening files,
    # getting configuration, and managing workspace folders.
    class Workspace
      extend T::Sig

      # @return [Client] the VS Code client
      sig { returns(Client) }
      attr_reader :client

      sig { params(client: Client).void }
      def initialize(client)
        @client = T.let(client, Client)
      end

      # Open a text document
      #
      # @param uri [String] the document URI
      # @return [Hash] the opened document
      sig { params(uri: String).returns(T::Hash[String, T.untyped]) }
      def open_text_document(uri:)
        result = client.call("workspace.openTextDocument", { uri: uri })
        result.is_a?(Hash) ? result : {}
      end

      # Get workspace configuration
      #
      # @param section [String, nil] optional configuration section
      # @return [Hash] the configuration
      sig { params(section: T.nilable(String)).returns(T::Hash[String, T.untyped]) }
      def get_configuration(section: nil)
        params = {}
        params[:section] = section unless section.nil?

        result = client.call("workspace.getConfiguration", params)
        result.is_a?(Hash) ? result : {}
      end

      # Get workspace folders
      #
      # @return [Array<Hash>] the workspace folders
      sig { returns(T::Array[T::Hash[String, T.untyped]]) }
      def workspace_folders
        result = client.call("workspace.getWorkspaceFolders", {})
        result.is_a?(Array) ? result : []
      end

      # Get workspace root path
      #
      # @return [String, nil] the workspace root path
      sig { returns(T.nilable(String)) }
      def root_path
        result = client.call("workspace.getRootPath", {})
        result.is_a?(String) ? result : nil
      end

      # Find files in workspace
      #
      # @param pattern [String] the glob pattern
      # @param exclude [String, nil] optional exclude pattern
      # @param max_results [Integer, nil] optional maximum number of results
      # @return [Array<String>] the file URIs
      sig { params(pattern: String, exclude: T.nilable(String), max_results: T.nilable(Integer)).returns(T::Array[String]) }
      def find_files(pattern, exclude: nil, max_results: nil)
        params = { pattern: pattern }
        params[:exclude] = exclude unless exclude.nil?
        params[:maxResults] = max_results unless max_results.nil?

        result = client.call("workspace.findFiles", params)
        result.is_a?(Array) ? result : []
      end

      # Save all dirty files
      #
      # @return [Boolean] true if all files were saved
      sig { returns(T::Boolean) }
      def save_all
        result = client.call("workspace.saveAll", {})
        result == true
      end

      # Apply workspace edit
      #
      # @param edit [Hash] the workspace edit
      # @return [Boolean] true if edit was applied
      sig { params(edit: T::Hash[Symbol, T.untyped]).returns(T::Boolean) }
      def apply_edit(edit)
        result = client.call("workspace.applyEdit", { edit: edit })
        result == true
      end
    end
  end
end
