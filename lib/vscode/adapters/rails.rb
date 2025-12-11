# typed: strict
# frozen_string_literal: true

require "rails/railtie"

module VSCode
  module Adapters
    # Rails adapter for vscode-api
    #
    # Provides a Rails engine that integrates seamlessly with Rails applications.
    #
    # @example
    #   # config/initializers/vscode_api.rb
    #   VSCode::API.configure do |config|
    #     config.enabled = Rails.env.development?
    #     config.port = 7658
    #     config.handlers = [MyHandler]
    #   end
    class Rails < ::Rails::Railtie
      extend T::Sig

      railtie_name :vscode_api

      config.vscode_api = VSCode::Configuration.new
      config.vscode_api.enabled = false

      # Start server after Rails initialization
      initializer "vscode_api.start_server", after: :load_config_initializers do |app|
        next unless app.config.vscode_api.enabled

        server_config = app.config.vscode_api
        server = VSCode::Server::HTTP.new(server_config)

        # Start server in a separate thread
        Thread.new do
          server.start
        end

        # Store server instance for shutdown
        app.config.vscode_api_server = server

        # Register shutdown hook
        at_exit do
          server.stop if server.running?
        end

        ::Rails.logger.info("vscode-api server started with Rails")
      end

      # Add rake tasks
      rake_tasks do
        load File.expand_path("../../../tasks/vscode_api.rake", __dir__)
      end

      # Add generators
      generators do
        require_relative "../generators/handler_generator"
      end
    end
  end
end
