# beacon-rails

Rails SDK for [Beacon](https://beaconstatus.com) status pages. Report incidents, update component status, and send heartbeats from your Rails application.

## Installation

Add to your Gemfile:

```ruby
gem "beacon-rails"
```

Then run:

```
bundle install
```

## Configuration

Create an initializer at `config/initializers/beacon.rb`:

```ruby
Beacon.configure do |config|
  config.token     = ENV["BEACON_API_TOKEN"]   # Required - your API token
  config.page_slug = ENV["BEACON_PAGE_SLUG"]   # Required - your status page slug
  config.base_url  = "https://app.beaconstatus.com" # Optional (default)
  config.timeout   = 10                        # Optional - HTTP timeout in seconds (default: 10)
  config.async     = true                      # Optional - fire-and-forget via Thread (default: true)
end
```

All configuration options also read from environment variables by default, so you can skip the initializer entirely if you set `BEACON_API_TOKEN`, `BEACON_PAGE_SLUG`, and optionally `BEACON_BASE_URL` and `BEACON_TIMEOUT`.

## Usage

### Create an incident

```ruby
Beacon.create_incident(
  title: "Database connectivity issues",
  impact: "major",
  state: "investigating",
  message: "We are investigating reports of slow database queries."
)
```

### Update an incident

```ruby
Beacon.update_incident("incident_abc123",
  title: "Database connectivity issues (update)",
  impact: "minor",
  state: "identified"
)
```

### Add a timeline update to an incident

```ruby
Beacon.add_incident_update("incident_abc123",
  message: "The root cause has been identified. A fix is being deployed."
)
```

### Resolve an incident

```ruby
Beacon.resolve_incident("incident_abc123",
  message: "The issue has been resolved. All systems are operational."
)
```

### Update a component's status

```ruby
Beacon.update_component("component_xyz",
  status: "degraded_performance",
  description: "Response times are elevated."
)
```

### Send a heartbeat

Heartbeats use a dedicated token passed in the URL (no API key required):

```ruby
Beacon.heartbeat("your-heartbeat-token")
```

## Async mode

By default, `async` is enabled. All API calls are dispatched in a background thread so they never block your request cycle. The methods return `{ "status" => "queued" }` immediately.

Set `config.async = false` if you need synchronous responses (for example, in a background job where you want to inspect the result).

## Error handling

The SDK is designed to never raise exceptions. If a request fails (network error, timeout, bad response), the method returns a hash with an `"error"` key and logs a warning via `Rails.logger.warn`.

```ruby
result = Beacon.create_incident(title: "Outage")
if result["error"]
  # handle gracefully
end
```

## Examples

### Health check endpoint

```ruby
# app/controllers/health_controller.rb
class HealthController < ApplicationController
  def show
    Beacon.heartbeat(ENV["BEACON_HEARTBEAT_TOKEN"])
    render json: { status: "ok" }
  end
end
```

### Heartbeat with Sidekiq/cron

```ruby
# app/jobs/heartbeat_job.rb
class HeartbeatJob < ApplicationJob
  def perform
    Beacon.heartbeat(ENV["BEACON_HEARTBEAT_TOKEN"])
  end
end

# config/initializers/sidekiq_cron.rb (using sidekiq-cron)
Sidekiq::Cron::Job.create(
  name: "Beacon heartbeat",
  cron: "*/5 * * * *",
  class: "HeartbeatJob"
)
```

### Reporting errors from exception handler

```ruby
# app/controllers/application_controller.rb
class ApplicationController < ActionController::Base
  rescue_from StandardError do |exception|
    Beacon.create_incident(
      title: "Unhandled exception: #{exception.class}",
      impact: "major",
      state: "investigating",
      message: exception.message
    )
    raise exception
  end
end
```

## License

MIT. See [LICENSE](LICENSE) for details.
