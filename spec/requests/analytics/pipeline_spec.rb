require "rails_helper"

RSpec.describe "Analytics pipeline", type: :request do
  it "creates ingestion, export, and deletion requests" do
    post "/analytics/events", params: {
      identity_type: "user_id",
      identity_value: "123",
      event_name: "opened_dashboard",
      source: "web",
      idempotency_key: "req-ingest-1",
      properties: { feature: "analytics", email: "hidden@example.com" }
    }

    expect(response).to have_http_status(:created)
    token = JSON.parse(response.body).fetch("subject_token")

    post "/analytics/export_requests", params: { subject_token: token, idempotency_key: "req-export-1" }
    expect(response).to have_http_status(:accepted)
    export_id = JSON.parse(response.body).fetch("id")

    expect do
      PrivacyAnalytics::ProcessExportRequestJob.perform_now(export_id)
    end.to change { AnalyticsExportRequest.find(export_id).reload.status }.from("pending").to("completed")

    post "/analytics/deletion_requests", params: { subject_token: token, idempotency_key: "req-delete-1" }
    expect(response).to have_http_status(:accepted)
    deletion_id = JSON.parse(response.body).fetch("id")

    expect do
      PrivacyAnalytics::ProcessDeletionRequestJob.perform_now(deletion_id)
    end.to change { AnalyticsDeletionRequest.find(deletion_id).reload.status }.from("pending").to("completed")
  end
end
