# typed: strict
# frozen_string_literal: true

module VSCode
  module API
    # VS Code Window API
    #
    # Provides methods for interacting with the VS Code window, including showing messages,
    # input boxes, quick picks, and managing the status bar.
    class Window
      extend T::Sig

      # @return [Client] the VS Code client
      sig { returns(Client) }
      attr_reader :client

      sig { params(client: Client).void }
      def initialize(client)
        @client = T.let(client, Client)
      end

      # Show an information message
      #
      # @param message [String] the message to show
      # @param items [Array<String>] optional items to show as buttons
      # @return [String, nil] the selected item, or nil if dismissed
      sig { params(message: String, items: T::Array[String]).returns(T.nilable(String)) }
      def show_information_message(message, *items)
        result = client.call("window.showInformationMessage", {
          message: message,
          items: items
        })

        result.is_a?(Hash) ? result["selectedItem"] : result
      end

      # Show a warning message
      #
      # @param message [String] the message to show
      # @param items [Array<String>] optional items to show as buttons
      # @return [String, nil] the selected item, or nil if dismissed
      sig { params(message: String, items: T::Array[String]).returns(T.nilable(String)) }
      def show_warning_message(message, *items)
        result = client.call("window.showWarningMessage", {
          message: message,
          items: items
        })

        result.is_a?(Hash) ? result["selectedItem"] : result
      end

      # Show an error message
      #
      # @param message [String] the message to show
      # @param items [Array<String>] optional items to show as buttons
      # @return [String, nil] the selected item, or nil if dismissed
      sig { params(message: String, items: T::Array[String]).returns(T.nilable(String)) }
      def show_error_message(message, *items)
        result = client.call("window.showErrorMessage", {
          message: message,
          items: items
        })

        result.is_a?(Hash) ? result["selectedItem"] : result
      end

      # Show an input box
      #
      # @param prompt [String] the prompt to show
      # @param placeholder [String, nil] optional placeholder text
      # @param value [String, nil] optional default value
      # @return [String, nil] the entered value, or nil if dismissed
      sig do
        params(
          prompt: String,
          placeholder: T.nilable(String),
          value: T.nilable(String)
        ).returns(T.nilable(String))
      end
      def show_input_box(prompt:, placeholder: nil, value: nil)
        params = { prompt: prompt }
        params[:placeholder] = placeholder unless placeholder.nil?
        params[:value] = value unless value.nil?

        result = client.call("window.showInputBox", params)
        result.is_a?(Hash) ? result["value"] : result
      end

      # Show a quick pick
      #
      # @param items [Array<String>] the items to show
      # @param placeholder [String, nil] optional placeholder text
      # @return [String, nil] the selected item, or nil if dismissed
      sig { params(items: T::Array[String], placeholder: T.nilable(String)).returns(T.nilable(String)) }
      def show_quick_pick(items, placeholder: nil)
        params = { items: items }
        params[:placeholder] = placeholder unless placeholder.nil?

        result = client.call("window.showQuickPick", params)
        result.is_a?(Hash) ? result["selectedItem"] : result
      end

      # Set status bar message
      #
      # @param text [String] the status bar text
      # @param timeout [Integer, nil] optional timeout in milliseconds
      # @return [void]
      sig { params(text: String, timeout: T.nilable(Integer)).void }
      def set_status_bar_message(text, timeout: nil)
        params = { text: text }
        params[:timeout] = timeout unless timeout.nil?

        client.call("window.setStatusBarMessage", params)
        nil
      end

      # Show a text document
      #
      # @param uri [String] the document URI
      # @param options [Hash] optional view options
      # @return [void]
      sig { params(uri: String, options: T::Hash[Symbol, T.untyped]).void }
      def show_text_document(uri, **options)
        params = { uri: uri }.merge(options)
        client.call("window.showTextDocument", params)
        nil
      end

      # Get the active text editor
      #
      # @return [Hash, nil] the active text editor, or nil if none
      sig { returns(T.nilable(T::Hash[String, T.untyped])) }
      def active_text_editor
        result = client.call("window.getActiveTextEditor", {})
        result.is_a?(Hash) ? result : nil
      end

      # Get all visible text editors
      #
      # @return [Array<Hash>] the visible text editors
      sig { returns(T::Array[T::Hash[String, T.untyped]]) }
      def visible_text_editors
        result = client.call("window.getVisibleTextEditors", {})
        result.is_a?(Array) ? result : []
      end
    end
  end
end
