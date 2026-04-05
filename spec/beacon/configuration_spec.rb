# frozen_string_literal: true

RSpec.describe Beacon::Configuration do
  describe "defaults" do
    it "sets token to nil when ENV is unset" do
      config = Beacon::Configuration.new
      expect(config.token).to be_nil
    end

    it "sets base_url to the default production URL" do
      config = Beacon::Configuration.new
      expect(config.base_url).to eq("https://app.beaconstatus.com")
    end

    it "sets page_slug to nil when ENV is unset" do
      config = Beacon::Configuration.new
      expect(config.page_slug).to be_nil
    end

    it "sets timeout to 10 by default" do
      config = Beacon::Configuration.new
      expect(config.timeout).to eq(10)
    end

    it "sets async to true by default" do
      config = Beacon::Configuration.new
      expect(config.async).to eq(true)
    end
  end

  describe "ENV-based configuration" do
    it "reads BEACON_API_TOKEN from ENV" do
      ENV["BEACON_API_TOKEN"] = "env-token-123"
      config = Beacon::Configuration.new
      expect(config.token).to eq("env-token-123")
    end

    it "reads BEACON_BASE_URL from ENV" do
      ENV["BEACON_BASE_URL"] = "https://custom.example.com"
      config = Beacon::Configuration.new
      expect(config.base_url).to eq("https://custom.example.com")
    end

    it "reads BEACON_PAGE_SLUG from ENV" do
      ENV["BEACON_PAGE_SLUG"] = "my-page"
      config = Beacon::Configuration.new
      expect(config.page_slug).to eq("my-page")
    end

    it "reads BEACON_TIMEOUT from ENV as an integer" do
      ENV["BEACON_TIMEOUT"] = "30"
      config = Beacon::Configuration.new
      expect(config.timeout).to eq(30)
    end
  end

  describe "attr_accessor" do
    it "allows setting token" do
      config = Beacon::Configuration.new
      config.token = "manual-token"
      expect(config.token).to eq("manual-token")
    end

    it "allows setting base_url" do
      config = Beacon::Configuration.new
      config.base_url = "https://other.example.com"
      expect(config.base_url).to eq("https://other.example.com")
    end

    it "allows setting page_slug" do
      config = Beacon::Configuration.new
      config.page_slug = "slug-123"
      expect(config.page_slug).to eq("slug-123")
    end

    it "allows setting timeout" do
      config = Beacon::Configuration.new
      config.timeout = 60
      expect(config.timeout).to eq(60)
    end

    it "allows setting async" do
      config = Beacon::Configuration.new
      config.async = false
      expect(config.async).to eq(false)
    end
  end
end
