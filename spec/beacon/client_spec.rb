# frozen_string_literal: true

RSpec.describe Beacon::Client do
  let(:base_url) { "https://app.beaconstatus.com" }
  let(:token) { "test-api-token" }
  let(:page_slug) { "my-status-page" }

  let(:config) do
    Beacon.configure do |c|
      c.token = token
      c.base_url = base_url
      c.page_slug = page_slug
      c.async = false
      c.timeout = 5
    end
    Beacon.configuration
  end

  subject(:client) { Beacon::Client.new(config) }

  describe "#create_incident" do
    let(:url) { "#{base_url}/api/v1/pages/#{page_slug}/incidents" }

    it "sends a POST with title only" do
      stub = stub_request(:post, url)
        .with(
          body: { title: "Outage" }.to_json,
          headers: {
            "Content-Type" => "application/json",
            "Authorization" => "Bearer #{token}"
          }
        )
        .to_return(status: 201, body: { "id" => "inc-1" }.to_json)

      result = client.create_incident(title: "Outage")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => "inc-1" })
    end

    it "includes optional impact, state, and message when provided" do
      stub = stub_request(:post, url)
        .with(
          body: { title: "Outage", impact: "major", state: "investigating", message: "Looking into it" }.to_json
        )
        .to_return(status: 201, body: { "id" => "inc-2" }.to_json)

      result = client.create_incident(
        title: "Outage",
        impact: "major",
        state: "investigating",
        message: "Looking into it"
      )
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => "inc-2" })
    end

    it "omits nil optional fields from the body" do
      stub = stub_request(:post, url)
        .with(body: { title: "Partial" }.to_json)
        .to_return(status: 201, body: { "id" => "inc-3" }.to_json)

      client.create_incident(title: "Partial", impact: nil, state: nil, message: nil)
      expect(stub).to have_been_requested
    end
  end

  describe "#update_incident" do
    let(:incident_id) { "inc-42" }
    let(:url) { "#{base_url}/api/v1/incidents/#{incident_id}" }

    it "sends a PATCH with allowed attributes" do
      stub = stub_request(:patch, url)
        .with(body: { title: "Updated", impact: "minor" }.to_json)
        .to_return(status: 200, body: { "id" => incident_id }.to_json)

      result = client.update_incident(incident_id, title: "Updated", impact: "minor")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => incident_id })
    end

    it "filters out disallowed attributes" do
      stub = stub_request(:patch, url)
        .with(body: { title: "Valid" }.to_json)
        .to_return(status: 200, body: { "id" => incident_id }.to_json)

      result = client.update_incident(incident_id, title: "Valid", bogus: "ignored", other: "nope")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => incident_id })
    end

    it "returns an error hash when no valid attributes are provided" do
      result = client.update_incident(incident_id, bogus: "nothing")
      expect(result).to eq({ "error" => "No valid attributes provided" })
    end

    it "sends resolved as a boolean" do
      stub = stub_request(:patch, url)
        .with(body: { resolved: true }.to_json)
        .to_return(status: 200, body: { "id" => incident_id }.to_json)

      client.update_incident(incident_id, resolved: true)
      expect(stub).to have_been_requested
    end
  end

  describe "#add_incident_update" do
    let(:incident_id) { "inc-99" }
    let(:url) { "#{base_url}/api/v1/incidents/#{incident_id}/updates" }

    it "sends a POST with the message" do
      stub = stub_request(:post, url)
        .with(body: { message: "We are investigating" }.to_json)
        .to_return(status: 201, body: { "id" => "upd-1" }.to_json)

      result = client.add_incident_update(incident_id, message: "We are investigating")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => "upd-1" })
    end
  end

  describe "#resolve_incident" do
    let(:incident_id) { "inc-50" }
    let(:patch_url) { "#{base_url}/api/v1/incidents/#{incident_id}" }
    let(:update_url) { "#{base_url}/api/v1/incidents/#{incident_id}/updates" }

    it "sends resolved: true via update_incident" do
      stub = stub_request(:patch, patch_url)
        .with(body: { resolved: true }.to_json)
        .to_return(status: 200, body: { "id" => incident_id }.to_json)

      result = client.resolve_incident(incident_id)
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => incident_id })
    end

    it "also adds an incident update when message is provided" do
      patch_stub = stub_request(:patch, patch_url)
        .with(body: { resolved: true }.to_json)
        .to_return(status: 200, body: { "id" => incident_id }.to_json)

      update_stub = stub_request(:post, update_url)
        .with(body: { message: "All clear" }.to_json)
        .to_return(status: 201, body: { "id" => "upd-2" }.to_json)

      result = client.resolve_incident(incident_id, message: "All clear")
      expect(patch_stub).to have_been_requested
      expect(update_stub).to have_been_requested
      expect(result).to eq({ "id" => incident_id })
    end

    it "does not add an update when the resolve call returns an error" do
      stub_request(:patch, patch_url)
        .to_return(status: 500, body: { "error" => "server error" }.to_json)

      update_stub = stub_request(:post, update_url)

      client.resolve_incident(incident_id, message: "All clear")
      expect(update_stub).not_to have_been_requested
    end
  end

  describe "#update_component" do
    let(:component_id) { "comp-7" }
    let(:url) { "#{base_url}/api/v1/pages/#{page_slug}/components/#{component_id}" }

    it "sends a PATCH with status" do
      stub = stub_request(:patch, url)
        .with(body: { status: "degraded" }.to_json)
        .to_return(status: 200, body: { "id" => component_id }.to_json)

      result = client.update_component(component_id, status: "degraded")
      expect(stub).to have_been_requested
      expect(result).to eq({ "id" => component_id })
    end

    it "includes description when provided" do
      stub = stub_request(:patch, url)
        .with(body: { status: "operational", description: "Back to normal" }.to_json)
        .to_return(status: 200, body: { "id" => component_id }.to_json)

      client.update_component(component_id, status: "operational", description: "Back to normal")
      expect(stub).to have_been_requested
    end

    it "omits description when nil" do
      stub = stub_request(:patch, url)
        .with(body: { status: "major_outage" }.to_json)
        .to_return(status: 200, body: { "id" => component_id }.to_json)

      client.update_component(component_id, status: "major_outage", description: nil)
      expect(stub).to have_been_requested
    end
  end

  describe "#heartbeat" do
    let(:heartbeat_token) { "hb-token-abc" }
    let(:url) { "#{base_url}/api/v1/heartbeat/#{heartbeat_token}" }

    it "sends a POST without an Authorization header" do
      stub = stub_request(:post, url)
        .with { |req| req.headers["Authorization"].nil? }
        .to_return(status: 200, body: "")

      result = client.heartbeat(heartbeat_token)
      expect(stub).to have_been_requested
      expect(result).to eq({ "status" => 200 })
    end

    it "still includes Content-Type header" do
      stub = stub_request(:post, url)
        .with(headers: { "Content-Type" => "application/json" })
        .to_return(status: 200, body: "")

      client.heartbeat(heartbeat_token)
      expect(stub).to have_been_requested
    end
  end

  describe "async mode" do
    it "returns a queued status hash when async is true" do
      config.async = true

      stub_request(:post, "#{base_url}/api/v1/heartbeat/hb-async-1")
        .to_return(status: 200, body: "")

      result = client.heartbeat("hb-async-1")
      expect(result).to eq({ "status" => "queued" })
    end

    it "performs the request in a thread when async is true" do
      config.async = true

      stub = stub_request(:post, "#{base_url}/api/v1/heartbeat/hb-async-2")
        .to_return(status: 200, body: "")

      client.heartbeat("hb-async-2")
      sleep 0.2 # give the thread time to execute

      expect(stub).to have_been_requested
    end
  end

  describe "error handling" do
    let(:url) { "#{base_url}/api/v1/pages/#{page_slug}/incidents" }

    it "returns an error hash when the HTTP request raises an exception" do
      stub_request(:post, url).to_raise(Errno::ECONNREFUSED)

      result = client.create_incident(title: "Fail")
      expect(result).to have_key("error")
      expect(result["error"]).to include("Connection refused")
    end

    it "returns an error hash on timeout" do
      stub_request(:post, url).to_timeout

      result = client.create_incident(title: "Timeout")
      expect(result).to have_key("error")
    end
  end

  describe "response parsing" do
    let(:url) { "#{base_url}/api/v1/pages/#{page_slug}/incidents" }

    it "parses a JSON response body" do
      stub_request(:post, url)
        .to_return(status: 200, body: { "id" => "123", "title" => "Test" }.to_json)

      result = client.create_incident(title: "Test")
      expect(result).to eq({ "id" => "123", "title" => "Test" })
    end

    it "returns status code when body is empty" do
      stub_request(:post, url)
        .to_return(status: 204, body: "")

      result = client.create_incident(title: "Empty")
      expect(result).to eq({ "status" => 204 })
    end

    it "returns status and raw body when body is not valid JSON" do
      stub_request(:post, url)
        .to_return(status: 200, body: "not json at all")

      result = client.create_incident(title: "Bad JSON")
      expect(result).to eq({ "status" => 200, "body" => "not json at all" })
    end
  end

  describe "request construction" do
    let(:url) { "#{base_url}/api/v1/pages/#{page_slug}/incidents" }

    it "uses HTTPS when base_url uses https" do
      stub = stub_request(:post, url)
        .to_return(status: 200, body: "")

      client.create_incident(title: "SSL test")
      expect(stub).to have_been_requested
    end

    it "raises on unsupported HTTP methods" do
      expect {
        client.send(:build_request, :delete, URI.parse(url))
      }.to raise_error(ArgumentError, /Unsupported HTTP method: delete/)
    end
  end
end
