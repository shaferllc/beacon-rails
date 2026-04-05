# frozen_string_literal: true

require "webmock/rspec"
require "beacon"

WebMock.disable_net_connect!

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.order = :random
  Kernel.srand config.seed

  config.before(:each) do
    Beacon.reset!
    ENV.delete("BEACON_API_TOKEN")
    ENV.delete("BEACON_BASE_URL")
    ENV.delete("BEACON_PAGE_SLUG")
    ENV.delete("BEACON_TIMEOUT")
  end
end
