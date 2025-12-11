# frozen_string_literal: true

require_relative "lib/vscode/version"

Gem::Specification.new do |spec|
  spec.name = "vscode-api"
  spec.version = VSCode::VERSION
  spec.authors = ["Manus AI"]
  spec.email = ["dev@manus.im"]

  spec.summary = "Connect VS Code to Ruby applications via JSON-RPC-LD"
  spec.description = <<~DESC
    vscode-api is a Ruby gem that creates a bidirectional bridge between Visual Studio Code 
    and Ruby applications using the JSON-RPC-LD protocol. It enables Ruby developers to 
    programmatically control VS Code, respond to editor events, and create rich integrations 
    without writing JavaScript extensions. Supports local, Docker, and remote deployments, 
    with framework adapters for Sinatra and Rails.
  DESC
  spec.homepage = "https://github.com/magenticmarketactualskill/vscode-api"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.3.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["documentation_uri"] = "https://rubydoc.info/gems/vscode-api"

  # Specify which files should be added to the gem when it is released.
  spec.files = Dir.glob(%w[
    lib/**/*.rb
    shapes/**/*.ttl
    sig/**/*.rbs
    LICENSE.txt
    README.md
    CHANGELOG.md
  ])
  spec.bindir = "exe"
  spec.executables = spec.files.grep(%r{\Aexe/}) { |f| File.basename(f) }
  spec.require_paths = ["lib"]

  # Runtime dependencies
  spec.add_dependency "async", "~> 2.0"
  spec.add_dependency "async-http", "~> 0.60"
  spec.add_dependency "async-websocket", "~> 0.25"
  spec.add_dependency "json-ld", "~> 3.3"
  spec.add_dependency "shacl", "~> 0.3"
  spec.add_dependency "sorbet-runtime", "~> 0.5"
  spec.add_dependency "zeitwerk", "~> 2.6"

  # Development dependencies
  spec.add_development_dependency "bundler", "~> 2.0"
  spec.add_development_dependency "cucumber", "~> 9.0"
  spec.add_development_dependency "rake", "~> 13.0"
  spec.add_development_dependency "rspec", "~> 3.12"
  spec.add_development_dependency "rubocop", "~> 1.50"
  spec.add_development_dependency "rubocop-performance", "~> 1.16"
  spec.add_development_dependency "rubocop-rspec", "~> 2.20"
  spec.add_development_dependency "simplecov", "~> 0.22"
  spec.add_development_dependency "sorbet", "~> 0.5"
  spec.add_development_dependency "tapioca", "~> 0.11"
  spec.add_development_dependency "webmock", "~> 3.18"
  spec.add_development_dependency "yard", "~> 0.9"
end
