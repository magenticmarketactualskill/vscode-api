# vscode-api

A Ruby gem that creates a bidirectional bridge between Visual Studio Code and Ruby applications using the JSON-RPC-LD protocol.

## Features

- **Programmatic VS Code Control**: Call VS Code API methods directly from Ruby code
- **Event Handling**: Respond to VS Code events (file saves, editor changes, etc.) in Ruby
- **Multiple Deployment Modes**: Works with local, Docker, and remote Ruby applications
- **Framework Integration**: Built-in adapters for Sinatra and Rails
- **Type Safety**: Full Sorbet type annotations for static type checking
- **Semantic Validation**: JSON-RPC-LD with SHACL validation ensures data integrity

## Installation

Add this line to your application's Gemfile:

```ruby
gem 'vscode-api'
```

And then execute:

```bash
$ bundle install
```

Or install it yourself as:

```bash
$ gem install vscode-api
```

## Quick Start

### 1. Install the VS Code Extension

Install the companion VS Code extension from the marketplace:

```
ext install vscode-ruby-api
```

### 2. Configure the Gem

```ruby
require 'vscode-api'

VSCode.configure do |config|
  config.mode = :local
  config.port = 7658
  config.handlers = [MyHandler]
end
```

### 3. Create a Handler

```ruby
class MyHandler < VSCode::Handler
  on_event "workspace.didSaveTextDocument" do |params|
    document = params[:document]
    puts "Document saved: #{document[:uri]}"
  end
  
  on_command "myExtension.doSomething" do |args|
    { success: true, message: "Done!" }
  end
end
```

### 4. Call VS Code API from Ruby

```ruby
client = VSCode::Client.new

# Show messages
client.window.show_information_message("Hello from Ruby!")
client.window.show_warning_message("Are you sure?", "Yes", "No")
client.window.show_error_message("Something went wrong")

# Open files
client.workspace.open_text_document(uri: "file:///path/to/file.rb")

# Execute commands
client.commands.execute_command("workbench.action.files.save")
```

## Framework Integration

### Sinatra

```ruby
require 'sinatra'
require 'vscode-api/adapters/sinatra'

class MyApp < Sinatra::Base
  register VSCode::Adapters::Sinatra
  
  vscode_api do |config|
    config.port = 7658
    config.handlers = [MyHandler]
  end
  
  get '/' do
    # Your Sinatra routes
    "Hello World"
  end
end
```

### Rails

```ruby
# config/initializers/vscode_api.rb
VSCode::API.configure do |config|
  config.enabled = Rails.env.development?
  config.port = 7658
  config.handlers = [
    MyHandler,
    AnotherHandler
  ]
end
```

Generate a new handler:

```bash
$ rails generate vscode_api:handler MyHandler
```

## Deployment Modes

### Local Mode (Development)

Ruby application runs on localhost, VS Code connects directly.

```ruby
VSCode.configure do |config|
  config.mode = :local
  config.host = "127.0.0.1"
  config.port = 7658
end
```

### Docker Mode

Ruby application runs in Docker container, VS Code connects from host.

```ruby
VSCode.configure do |config|
  config.mode = :docker
  config.host = "0.0.0.0"  # Bind to all interfaces
  config.port = 7658
end
```

Docker Compose configuration:

```yaml
services:
  app:
    build: .
    ports:
      - "7658:7658"
    environment:
      - VSCODE_API_MODE=docker
```

### Remote Mode

Ruby application runs on remote server, VS Code connects over HTTPS.

```ruby
VSCode.configure do |config|
  config.mode = :remote
  config.remote_url = "https://api.example.com"
  config.api_key = ENV['VSCODE_API_KEY']
  config.tls_enabled = true
end
```

## VS Code API

The gem provides Ruby interfaces for the following VS Code APIs:

### Window API

```ruby
client.window.show_information_message("Info")
client.window.show_warning_message("Warning")
client.window.show_error_message("Error")
client.window.show_input_box(prompt: "Enter name:")
client.window.show_quick_pick(["Option 1", "Option 2"])
client.window.set_status_bar_message("Status")
client.window.active_text_editor
client.window.visible_text_editors
```

### Workspace API

```ruby
client.workspace.open_text_document(uri: "file:///path")
client.workspace.get_configuration(section: "editor")
client.workspace.workspace_folders
client.workspace.root_path
client.workspace.find_files("**/*.rb")
client.workspace.save_all
```

### Commands API

```ruby
client.commands.execute_command("workbench.action.files.save")
client.commands.get_commands
```

## Event Handling

Register handlers for VS Code events:

```ruby
class MyHandler < VSCode::Handler
  # File save events
  on_event "workspace.didSaveTextDocument" do |params|
    puts "Saved: #{params[:document][:uri]}"
  end
  
  # File open events
  on_event "workspace.didOpenTextDocument" do |params|
    puts "Opened: #{params[:document][:uri]}"
  end
  
  # Editor selection change
  on_event "window.onDidChangeTextEditorSelection" do |params|
    puts "Selection changed in: #{params[:textEditor][:document][:uri]}"
  end
end
```

## Configuration

### Full Configuration Options

```ruby
VSCode.configure do |config|
  # Mode: :local, :docker, :remote
  config.mode = :local
  
  # Server settings
  config.port = 7658
  config.host = "127.0.0.1"
  
  # Transport: :http, :websocket
  config.transport = :http
  
  # Validation: :strict, :warn, :off
  config.validation = :strict
  
  # Timeouts and retries
  config.timeout = 30
  config.max_reconnect_attempts = 10
  config.reconnect_base_delay = 1.0
  
  # Handlers
  config.handlers = [MyHandler, AnotherHandler]
  
  # Remote mode settings
  config.remote_url = "https://api.example.com"
  config.api_key = ENV['VSCODE_API_KEY']
  
  # TLS settings
  config.tls_enabled = false
  config.tls_cert_path = "/path/to/cert.pem"
  config.tls_key_path = "/path/to/key.pem"
  
  # Logging
  config.logger.level = Logger::INFO
end
```

## Development

After checking out the repo, run `bin/setup` to install dependencies. Then, run `rake spec` to run the tests. You can also run `bin/console` for an interactive prompt that will allow you to experiment.

To install this gem onto your local machine, run `bundle exec rake install`.

### Running Tests

```bash
# Run RSpec unit tests
$ bundle exec rspec

# Run Cucumber features
$ bundle exec cucumber

# Run all tests
$ bundle exec rake test

# Run with coverage
$ bundle exec rake spec
$ open coverage/index.html
```

### Type Checking

```bash
# Run Sorbet type checker
$ bundle exec srb tc

# Generate RBI files
$ bundle exec tapioca gem
$ bundle exec tapioca dsl
```

### Linting

```bash
$ bundle exec rubocop
$ bundle exec rubocop -a  # Auto-correct
```

## Architecture

The gem uses JSON-RPC-LD (JSON-RPC with JSON-LD contexts and SHACL validation) for communication:

1. **Ruby Client** → JSON-RPC-LD request → **VS Code Extension**
2. **VS Code Extension** → Calls VS Code API → Returns result
3. **VS Code Extension** → JSON-RPC-LD response → **Ruby Client**

All data is validated against SHACL shapes to ensure type safety and semantic correctness.

## Contributing

Bug reports and pull requests are welcome on GitHub at https://github.com/magenticmarketactualskill/vscode-api.

## License

The gem is available as open source under the terms of the [MIT License](https://opensource.org/licenses/MIT).

## Credits

Built with:
- [JSON-RPC 2.0](https://www.jsonrpc.org/specification)
- [JSON-LD 1.1](https://www.w3.org/TR/json-ld11/)
- [SHACL](https://www.w3.org/TR/shacl/)
- [Sorbet](https://sorbet.org/)
