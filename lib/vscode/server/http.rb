# typed: strict
# frozen_string_literal: true

require "webrick"
require "json"

module VSCode
  module Server
    # HTTP transport implementation for JSON-RPC-LD server
    class HTTP < Base
      extend T::Sig

      # @return [WEBrick::HTTPServer, nil] the HTTP server
      sig { returns(T.nilable(WEBrick::HTTPServer)) }
      attr_reader :server

      private

      sig { void }
      def start_server
        @server = T.let(
          WEBrick::HTTPServer.new(
            Port: config.port,
            BindAddress: config.host,
            Logger: webrick_logger,
            AccessLog: []
          ),
          T.nilable(WEBrick::HTTPServer)
        )

        T.must(@server).mount_proc("/") do |req, res|
          handle_http_request(req, res)
        end

        # Start server in a separate thread
        @server_thread = T.let(
          Thread.new { T.must(@server).start },
          T.nilable(Thread)
        )

        VSCode.logger.info("HTTP server listening on http://#{config.host}:#{config.port}")
      end

      sig { void }
      def stop_server
        T.must(@server).shutdown if @server
        T.must(@server_thread).join if @server_thread
        @server = nil
        @server_thread = nil
      end

      sig { params(req: WEBrick::HTTPRequest, res: WEBrick::HTTPResponse).void }
      def handle_http_request(req, res)
        # Set CORS headers for development
        res["Access-Control-Allow-Origin"] = "*"
        res["Access-Control-Allow-Methods"] = "POST, OPTIONS"
        res["Access-Control-Allow-Headers"] = "Content-Type, Authorization"

        # Handle OPTIONS preflight
        if req.request_method == "OPTIONS"
          res.status = 204
          return
        end

        # Only accept POST requests
        unless req.request_method == "POST"
          res.status = 405
          res["Content-Type"] = "application/json"
          res.body = JSON.generate({
            "jsonrpc" => "2.0",
            "error" => {
              "code" => -32600,
              "message" => "Invalid Request",
              "data" => "Only POST requests are accepted"
            },
            "id" => nil
          })
          return
        end

        # Parse request body
        begin
          request_data = JSON.parse(req.body)
        rescue JSON::ParserError => e
          res.status = 400
          res["Content-Type"] = "application/json"
          res.body = JSON.generate({
            "jsonrpc" => "2.0",
            "error" => {
              "code" => -32700,
              "message" => "Parse error",
              "data" => e.message
            },
            "id" => nil
          })
          return
        end

        # Handle request
        response_data = handle_request(request_data)

        # Send response
        res.status = 200
        res["Content-Type"] = "application/json"
        res.body = JSON.generate(response_data)
      rescue StandardError => e
        VSCode.logger.error("Error handling HTTP request: #{e.message}")
        VSCode.logger.error(e.backtrace.join("\n"))

        res.status = 500
        res["Content-Type"] = "application/json"
        res.body = JSON.generate({
          "jsonrpc" => "2.0",
          "error" => {
            "code" => -32603,
            "message" => "Internal error",
            "data" => e.message
          },
          "id" => nil
        })
      end

      sig { returns(WEBrick::Log) }
      def webrick_logger
        WEBrick::Log.new(
          $stdout,
          case config.logger.level
          when Logger::DEBUG then WEBrick::Log::DEBUG
          when Logger::INFO then WEBrick::Log::INFO
          when Logger::WARN then WEBrick::Log::WARN
          when Logger::ERROR then WEBrick::Log::ERROR
          else WEBrick::Log::INFO
          end
        )
      end
    end
  end
end
