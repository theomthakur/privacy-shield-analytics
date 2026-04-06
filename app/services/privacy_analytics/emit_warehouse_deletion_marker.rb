module PrivacyAnalytics
  class EmitWarehouseDeletionMarker
    def self.call(deletion_request:)
      AnalyticsWarehouseDeletionMarker.create!(
        analytics_deletion_request: deletion_request,
        subject_token: deletion_request.subject_token,
        status: "pending",
        emitted_at: Time.current
      )
    end
  end
end
