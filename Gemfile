# frozen_string_literal: true

source "https://rubygems.org"

# Specify your gem's dependencies in vscode-api.gemspec
gemspec

gem "rake", "~> 13.0"

group :development, :test do
  gem "debug", "~> 1.8"
  gem "pry", "~> 0.14"
  gem "pry-byebug", "~> 3.10"
end

group :test do
  gem "rspec", "~> 3.12"
  gem "rspec-sorbet", "~> 1.0"
  gem "cucumber", "~> 9.0"
  gem "webmock", "~> 3.18"
  gem "simplecov", "~> 0.22"
  gem "simplecov-console", "~> 0.9"
end

group :development do
  gem "rubocop", "~> 1.50"
  gem "rubocop-performance", "~> 1.16"
  gem "rubocop-rspec", "~> 2.20"
  gem "sorbet", "~> 0.5"
  gem "tapioca", "~> 0.11", require: false
  gem "yard", "~> 0.9"
  gem "redcarpet", "~> 3.6" # For YARD markdown
end
