require "rails_helper"

RSpec.describe PrivacyAnalytics::DeleteSubjectData do
  describe ".call" do
    it "deletes subject rows and emits a warehouse marker" do
      request = AnalyticsDeletionRequest.create!(
        subject_token: "subject-xyz",
        request_idempotency_key: "spec-delete-1",
        status: "pending",
        requested_at: Time.current
      )

      AnalyticsIdentity.create!(
        subject_token: "subject-xyz",
        identity_type: "user_id",
        identity_value_hash: "hash-123"
      )

      AnalyticsEvent.create!(
        subject_token: "subject-xyz",
        event_name: "clicked",
        source: "web",
        ingest_idempotency_key: "spec-event-1",
        event_properties: { "feature" => "search" },
        occurred_at: Time.current,
        expires_at: 30.days.from_now
      )

      report = described_class.call(request.id)

      expect(report["analytics_events_deleted"]).to eq(1)
      expect(report["analytics_identities_deleted"]).to eq(1)
      expect(report["warehouse_delete_marker_emitted"]).to eq(true)
      expect(AnalyticsWarehouseDeletionMarker.where(subject_token: "subject-xyz").count).to eq(1)
      expect(request.reload.status).to eq("completed")
    end
  end
end
