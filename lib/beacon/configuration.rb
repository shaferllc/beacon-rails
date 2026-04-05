# frozen_string_literal: true

module Beacon
  class Configuration
    attr_accessor :token, :base_url, :page_slug, :timeout, :async

    def initialize
      @token = ENV["BEACON_API_TOKEN"]
      @base_url = ENV.fetch("BEACON_BASE_URL", "https://app.beaconstatus.com")
      @page_slug = ENV["BEACON_PAGE_SLUG"]
      @timeout = Integer(ENV.fetch("BEACON_TIMEOUT", "10"))
      @async = true
    end
  end
end
