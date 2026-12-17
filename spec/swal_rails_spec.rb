# frozen_string_literal: true

RSpec.describe SwalRails do
  it "has a version number" do
    expect(SwalRails::VERSION).to match(/\A\d+\.\d+\.\d+(\.[a-z]+\d*)?\z/)
  end

  it "pins a SweetAlert2 version" do
    expect(SwalRails::SWEETALERT2_VERSION).to match(/\A11\./)
  end

  it "vendors the pinned SweetAlert2 version in every JS build" do
    root = File.expand_path("../vendor/javascript/sweetalert2", __dir__)
    banners = Dir["#{root}/*.js"].map { |f| File.read(f)[/sweetalert2 v([\d.]+)/, 1] }
    expect(banners.uniq).to eq([SwalRails::SWEETALERT2_VERSION])
  end

  describe ".configure" do
    it "yields the configuration" do
      original = described_class.configuration.confirm_mode
      described_class.configure do |config|
        config.confirm_mode = :turbo_override
      end
      expect(described_class.configuration.confirm_mode).to eq(:turbo_override)
    ensure
      described_class.configuration.confirm_mode = original
    end
  end
end
