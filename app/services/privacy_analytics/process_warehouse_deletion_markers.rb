module PrivacyAnalytics
  class ProcessWarehouseDeletionMarkers
    def self.call(consumer_name: "local-warehouse-consumer", limit: 500)
      markers = AnalyticsWarehouseDeletionMarker.where(status: "pending").order(:id).limit(limit)

      processed = 0
      failed = 0

      markers.find_each do |marker|
        begin
          marker.update!(status: "processing", consumer_name: consumer_name)

          # Replace this stub with warehouse-specific delete SQL execution.
          # Example: DELETE FROM events WHERE subject_token = :subject_token

          marker.update!(status: "completed", processed_at: Time.current)
          processed += 1
        rescue StandardError => e
          marker.update!(status: "failed", error_message: e.message.truncate(500))
          failed += 1
        end
      end

      { processed: processed, failed: failed }
    end
  end
end
