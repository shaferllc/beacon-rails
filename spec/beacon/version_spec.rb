# frozen_string_literal: true

RSpec.describe "Beacon::VERSION" do
  it "is defined" do
    expect(Beacon::VERSION).not_to be_nil
  end

  it "follows semver format" do
    expect(Beacon::VERSION).to match(/\A\d+\.\d+\.\d+\z/)
  end
end
