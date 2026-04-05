# frozen_string_literal: true

require "net/http"
require "json"
require "uri"

module Beacon
  class Client
    def initialize(configuration = Beacon.configuration)
      @config = configuration
    end

    # POST /api/v1/pages/{pageSlug}/incidents
    def create_incident(title:, impact: nil, state: nil, message: nil)
      body = { title: title }
      body[:impact] = impact if impact
      body[:state] = state if state
      body[:message] = message if message

      perform(:post, "/api/v1/pages/#{@config.page_slug}/incidents", body: body)
    end

    # PATCH /api/v1/incidents/{incidentId}
    def update_incident(id, **attrs)
      allowed = %i[title impact state resolved]
      body = attrs.slice(*allowed)
      return { "error" => "No valid attributes provided" } if body.empty?

      perform(:patch, "/api/v1/incidents/#{id}", body: body)
    end

    # POST /api/v1/incidents/{incidentId}/updates
    def add_incident_update(id, message:)
      perform(:post, "/api/v1/incidents/#{id}/updates", body: { message: message })
    end

    # Convenience: resolve an incident and optionally add a timeline update.
    def resolve_incident(id, message: nil)
      result = update_incident(id, resolved: true)

      if message && !result.key?("error")
        add_incident_update(id, message: message)
      end

      result
    end

    # PATCH /api/v1/pages/{pageSlug}/components/{componentId}
    def update_component(component_id, status:, description: nil)
      body = { status: status }
      body[:description] = description if description

      perform(:patch, "/api/v1/pages/#{@config.page_slug}/components/#{component_id}", body: body)
    end

    # POST /api/v1/heartbeat/{token}
    # No auth header required -- token is in the URL.
    def heartbeat(token)
      perform(:post, "/api/v1/heartbeat/#{token}", auth: false)
    end

    private

    def perform(method, path, body: nil, auth: true)
      if @config.async
        Thread.new { execute(method, path, body: body, auth: auth) }
        { "status" => "queued" }
      else
        execute(method, path, body: body, auth: auth)
      end
    rescue => e
      log_warning("Beacon request failed: #{e.message}")
      { "error" => e.message }
    end

    def execute(method, path, body: nil, auth: true)
      uri = URI.join(@config.base_url, path)

      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == "https"
      http.open_timeout = @config.timeout
      http.read_timeout = @config.timeout

      request = build_request(method, uri, body: body, auth: auth)
      response = http.request(request)

      parse_response(response)
    rescue => e
      log_warning("Beacon request failed: #{e.message}")
      { "error" => e.message }
    end

    def build_request(method, uri, body: nil, auth: true)
      klass = case method
              when :post  then Net::HTTP::Post
              when :patch then Net::HTTP::Patch
              else raise ArgumentError, "Unsupported HTTP method: #{method}"
              end

      request = klass.new(uri)
      request["Content-Type"] = "application/json"
      request["Authorization"] = "Bearer #{@config.token}" if auth
      request.body = JSON.generate(body) if body

      request
    end

    def parse_response(response)
      return { "status" => response.code.to_i } if response.body.nil? || response.body.empty?

      JSON.parse(response.body)
    rescue JSON::ParserError
      { "status" => response.code.to_i, "body" => response.body }
    end

    def log_warning(message)
      if defined?(Rails) && Rails.respond_to?(:logger) && Rails.logger
        Rails.logger.warn("[Beacon] #{message}")
      else
        $stderr.puts("[Beacon] #{message}")
      end
    end
  end
end
