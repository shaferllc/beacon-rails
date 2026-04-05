# frozen_string_literal: true

RSpec.describe Beacon do
  let(:base_url) { "https://app.beaconstatus.com" }
  let(:page_slug) { "test-page" }

  before do
    Beacon.configure do |c|
      c.token = "mod-token"
      c.base_url = base_url
      c.page_slug = page_slug
      c.async = false
    end
  end

  describe ".configuration" do
    it "returns a Configuration instance" do
      expect(Beacon.configuration).to be_a(Beacon::Configuration)
    end

    it "is memoized" do
      expect(Beacon.configuration).to be(Beacon.configuration)
    end
  end

  describe ".configure" do
    it "yields the configuration object" do
      Beacon.configure do |c|
        expect(c).to be_a(Beacon::Configuration)
        c.token = "block-token"
      end
      expect(Beacon.configuration.token).to eq("block-token")
    end
  end

  describe ".reset!" do
    it "resets configuration to defaults" do
      Beacon.configure { |c| c.token = "old-token" }
      Beacon.reset!
      expect(Beacon.configuration.token).to be_nil
    end

    it "clears the cached client" do
      # Access the client to create it
      stub_request(:post, "#{base_url}/api/v1/heartbeat/t")
        .to_return(status: 200, body: "")
      Beacon.heartbeat("t")

      Beacon.reset!
      Beacon.configure do |c|
        c.token = "new-token"
        c.base_url = base_url
        c.page_slug = page_slug
        c.async = false
      end

      stub = stub_request(:post, "#{base_url}/api/v1/heartbeat/t2")
        .to_return(status: 200, body: "")

      Beacon.heartbeat("t2")
      expect(stub).to have_been_requested
    end
  end

  describe "module-level delegation" do
    it ".create_incident delegates to client" do
      stub = stub_request(:post, "#{base_url}/api/v1/pages/#{page_slug}/incidents")
        .with(body: { title: "Delegated" }.to_json)
        .to_return(status: 201, body: { "id" => "d-1" }.to_json)

      result = Beacon.create_incident(title: "Delegated")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => "d-1" })
    end

    it ".update_incident delegates to client" do
      stub = stub_request(:patch, "#{base_url}/api/v1/incidents/inc-1")
        .with(body: { title: "New Title" }.to_json)
        .to_return(status: 200, body: { "id" => "inc-1" }.to_json)

      result = Beacon.update_incident("inc-1", title: "New Title")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => "inc-1" })
    end

    it ".add_incident_update delegates to client" do
      stub = stub_request(:post, "#{base_url}/api/v1/incidents/inc-1/updates")
        .with(body: { message: "Update" }.to_json)
        .to_return(status: 201, body: { "id" => "upd-1" }.to_json)

      result = Beacon.add_incident_update("inc-1", message: "Update")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => "upd-1" })
    end

    it ".resolve_incident delegates to client" do
      stub = stub_request(:patch, "#{base_url}/api/v1/incidents/inc-1")
        .with(body: { resolved: true }.to_json)
        .to_return(status: 200, body: { "id" => "inc-1" }.to_json)

      result = Beacon.resolve_incident("inc-1")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => "inc-1" })
    end

    it ".update_component delegates to client" do
      stub = stub_request(:patch, "#{base_url}/api/v1/pages/#{page_slug}/components/c-1")
        .with(body: { status: "degraded" }.to_json)
        .to_return(status: 200, body: { "id" => "c-1" }.to_json)

      result = Beacon.update_component("c-1", status: "degraded")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => "c-1" })
    end

    it ".heartbeat delegates to client" do
      stub = stub_request(:post, "#{base_url}/api/v1/heartbeat/hb-tok")
        .to_return(status: 200, body: "")

      result = Beacon.heartbeat("hb-tok")
      expect(stub).to have_been_requested
      expect(result).to eq({ "status" => 200 })
    end
  end
end
