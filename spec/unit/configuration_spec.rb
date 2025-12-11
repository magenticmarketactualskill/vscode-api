# typed: false
# frozen_string_literal: true

require "spec_helper"

RSpec.describe VSCode::Configuration do
  subject(:config) { described_class.new }

  describe "#initialize" do
    it "sets default values" do
      expect(config.mode).to eq(:local)
      expect(config.port).to eq(7658)
      expect(config.host).to eq("127.0.0.1")
      expect(config.transport).to eq(:http)
      expect(config.validation).to eq(:strict)
      expect(config.timeout).to eq(30)
      expect(config.max_reconnect_attempts).to eq(10)
      expect(config.reconnect_base_delay).to eq(1.0)
      expect(config.handlers).to eq([])
    end

    it "creates a logger" do
      expect(config.logger).to be_a(Logger)
    end
  end

  describe "#validate!" do
    context "with valid configuration" do
      it "does not raise an error" do
        expect { config.validate! }.not_to raise_error
      end
    end

    context "with invalid mode" do
      it "raises ConfigurationError" do
        config.mode = :invalid
        expect { config.validate! }.to raise_error(VSCode::ConfigurationError, /Invalid mode/)
      end
    end

    context "with invalid port" do
      it "raises ConfigurationError for negative port" do
        config.port = -1
        expect { config.validate! }.to raise_error(VSCode::ConfigurationError, /Invalid port/)
      end

      it "raises ConfigurationError for port > 65535" do
        config.port = 70_000
        expect { config.validate! }.to raise_error(VSCode::ConfigurationError, /Invalid port/)
      end
    end

    context "with invalid transport" do
      it "raises ConfigurationError" do
        config.transport = :invalid
        expect { config.validate! }.to raise_error(VSCode::ConfigurationError, /Invalid transport/)
      end
    end

    context "with invalid validation level" do
      it "raises ConfigurationError" do
        config.validation = :invalid
        expect { config.validate! }.to raise_error(VSCode::ConfigurationError, /Invalid validation level/)
      end
    end

    context "with remote mode" do
      before do
        config.mode = :remote
      end

      it "raises ConfigurationError without remote_url" do
        expect { config.validate! }.to raise_error(VSCode::ConfigurationError, /remote_url must be set/)
      end

      it "raises ConfigurationError with invalid remote_url" do
        config.remote_url = "invalid-url"
        expect { config.validate! }.to raise_error(VSCode::ConfigurationError, /must start with http/)
      end

      it "does not raise error with valid remote_url" do
        config.remote_url = "https://example.com"
        expect { config.validate! }.not_to raise_error
      end
    end
  end

  describe "attribute accessors" do
    it "allows setting and getting mode" do
      config.mode = :docker
      expect(config.mode).to eq(:docker)
    end

    it "allows setting and getting port" do
      config.port = 8080
      expect(config.port).to eq(8080)
    end

    it "allows setting and getting host" do
      config.host = "0.0.0.0"
      expect(config.host).to eq("0.0.0.0")
    end

    it "allows setting and getting transport" do
      config.transport = :websocket
      expect(config.transport).to eq(:websocket)
    end

    it "allows setting and getting validation" do
      config.validation = :warn
      expect(config.validation).to eq(:warn)
    end
  end
end
