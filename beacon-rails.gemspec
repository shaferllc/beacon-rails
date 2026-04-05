# frozen_string_literal: true

require_relative "lib/beacon/version"

Gem::Specification.new do |spec|
  spec.name          = "beacon-rails"
  spec.version       = Beacon::VERSION
  spec.authors       = ["Beacon"]
  spec.summary       = "Rails SDK for Beacon status pages"
  spec.description   = "Report incidents, update components, and send heartbeats to Beacon from your Rails app."
  spec.homepage      = "https://github.com/beacon-status/rails"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 3.1"

  spec.files         = Dir["lib/**/*", "LICENSE", "README.md"]
  spec.require_paths = ["lib"]

  spec.add_dependency "net-http"
end
