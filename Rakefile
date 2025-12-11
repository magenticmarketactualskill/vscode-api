# frozen_string_literal: true

require "bundler/gem_tasks"
require "rspec/core/rake_task"
require "cucumber/rake/task"
require "rubocop/rake_task"

RSpec::Core::RakeTask.new(:spec)
Cucumber::Rake::Task.new(:cucumber)
RuboCop::RakeTask.new

task default: %i[spec cucumber rubocop]

desc "Run all tests"
task test: %i[spec cucumber]

desc "Generate YARD documentation"
task :yard do
  sh "yard doc"
end

desc "Run Sorbet type checker"
task :sorbet do
  sh "bundle exec srb tc"
end

desc "Generate Sorbet RBI files"
task :tapioca do
  sh "bundle exec tapioca init" unless File.exist?("sorbet/config")
  sh "bundle exec tapioca gem"
  sh "bundle exec tapioca dsl"
end

desc "Start development server"
task :server do
  require_relative "lib/vscode-api"

  VSCode.configure do |config|
    config.mode = :local
    config.port = 7658
    config.logger.level = Logger::DEBUG
  end

  server = VSCode::Server::HTTP.new
  puts "Starting development server on http://#{server.config.host}:#{server.config.port}"
  puts "Press Ctrl+C to stop"

  trap("INT") do
    puts "\nStopping server..."
    server.stop
    exit
  end

  server.start
  sleep
end
