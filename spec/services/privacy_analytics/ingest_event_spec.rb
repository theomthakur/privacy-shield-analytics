require "rails_helper"

RSpec.describe PrivacyAnalytics::IngestEvent do
  describe ".call" do
    it "stores only allowlisted properties" do
      allow(PrivacyAnalytics::Tokenization).to receive(:subject_token).and_return("subject-1")
      allow(PrivacyAnalytics::Tokenization).to receive(:value_hash).and_return("value-hash-1")

      described_class.call(
        identity_type: "email",
        identity_value: "user@example.com",
        event_name: "button_clicked",
        source: "web",
        ingest_idempotency_key: "spec-ingest-1",
        properties: {
          feature: "search",
          page: "home",
          email: "user@example.com",
          phone: "+1-555-000-0000"
        }
      )

      event = AnalyticsEvent.order(:id).last
      expect(event.event_properties).to eq({ "feature" => "search", "page" => "home" })
    end
  end
end
