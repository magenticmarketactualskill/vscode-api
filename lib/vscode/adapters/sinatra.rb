# typed: strict
# frozen_string_literal: true

require "sinatra/base"

module VSCode
  module Adapters
    # Sinatra adapter for vscode-api
    #
    # Mounts the JSON-RPC-LD server as Sinatra middleware.
    #
    # @example
    #   require 'sinatra'
    #   require 'vscode-api/adapters/sinatra'
    #
    #   class MyApp < Sinatra::Base
    #     register VSCode::Adapters::Sinatra
    #
    #     vscode_api do |config|
    #       config.port = 7658
    #       config.handlers = [MyHandler]
    #     end
    #
    #     get '/' do
    #       "My App"
    #     end
    #   end
    module Sinatra
      extend T::Sig
      extend T::Helpers

      # Register the adapter with a Sinatra application
      #
      # @param app [Sinatra::Base] the Sinatra application
      # @return [void]
      def self.registered(app)
        app.helpers Helpers

        app.set :vscode_api_server, nil
        app.set :vscode_api_config, VSCode::Configuration.new

        # Start server when Sinatra starts
        app.before_run do
          config = settings.vscode_api_config
          server = VSCode::Server::HTTP.new(config)

          settings.set :vscode_api_server, server

          Thread.new do
            server.start
          end

          VSCode.logger.info("vscode-api server started with Sinatra")
        end

        # Stop server when Sinatra stops
        at_exit do
          server = app.settings.vscode_api_server
          server&.stop
        end
      end

      # Configuration DSL
      module Helpers
        extend T::Sig

        # Configure vscode-api
        #
        # @yield [Configuration] configuration object
        # @return [void]
        def vscode_api(&block)
          config = settings.vscode_api_config
          block.call(config) if block_given?
          config.validate!
        end
      end

      # Class methods added to Sinatra::Base
      module ClassMethods
        extend T::Sig

        # Configure vscode-api at the class level
        #
        # @yield [Configuration] configuration object
        # @return [void]
        sig { params(block: T.proc.params(config: Configuration).void).void }
        def vscode_api(&block)
          config = settings.vscode_api_config
          block.call(config) if block_given?
        end
      end

      def self.extended(base)
        base.extend(ClassMethods)
      end
    end
  end
end
