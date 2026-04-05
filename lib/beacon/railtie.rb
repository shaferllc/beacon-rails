# frozen_string_literal: true

require "rails/railtie"

module Beacon
  class Railtie < Rails::Railtie
    initializer "beacon.configure" do
      Beacon.configuration
    end
  end
end
