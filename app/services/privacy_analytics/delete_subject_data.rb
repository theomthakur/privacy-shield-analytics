module PrivacyAnalytics
  class DeleteSubjectData
    def self.call(deletion_request_id)
      request = AnalyticsDeletionRequest.find(deletion_request_id)
      request.update!(status: "processing")

      report = {}

      event_count = AnalyticsEvent.where(subject_token: request.subject_token).delete_all
      report["analytics_events_deleted"] = event_count

      identity_count = AnalyticsIdentity.where(subject_token: request.subject_token).delete_all
      report["analytics_identities_deleted"] = identity_count

      marker = EmitWarehouseDeletionMarker.call(deletion_request: request)
      report["warehouse_delete_marker_emitted"] = true
      report["warehouse_delete_marker_id"] = marker.id

      request.update!(
        status: "completed",
        completed_at: Time.current,
        deletion_report: report
      )

      report
    rescue StandardError
      request.update!(status: "failed") if request&.persisted?
      raise
    end
  end
end
