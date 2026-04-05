# frozen_string_literal: true

require_relative "beacon/version"
require_relative "beacon/configuration"
require_relative "beacon/client"

module Beacon
  class << self
    def configuration
      @configuration ||= Configuration.new
    end

    def configure
      yield(configuration)
    end

    def reset!
      @configuration = Configuration.new
      @client = nil
    end

    # -- Convenience methods that delegate to the singleton client -----------

    def create_incident(title:, impact: nil, state: nil, message: nil)
      client.create_incident(title: title, impact: impact, state: state, message: message)
    end

    def update_incident(id, **attrs)
      client.update_incident(id, **attrs)
    end

    def add_incident_update(id, message:)
      client.add_incident_update(id, message: message)
    end

    def resolve_incident(id, message: nil)
      client.resolve_incident(id, message: message)
    end

    def update_component(component_id, status:, description: nil)
      client.update_component(component_id, status: status, description: description)
    end

    def heartbeat(token)
      client.heartbeat(token)
    end

    private

    def client
      @client ||= Client.new
    end
  end
end

require_relative "beacon/railtie" if defined?(Rails::Railtie)
