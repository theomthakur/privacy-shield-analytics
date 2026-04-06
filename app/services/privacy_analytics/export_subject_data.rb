module PrivacyAnalytics
  class ExportSubjectData
    def self.call(export_request_id)
      request = AnalyticsExportRequest.find(export_request_id)
      request.update!(status: "processing")

      payload = {
        subject_token: request.subject_token,
        exported_at: Time.current.iso8601,
        events: AnalyticsEvent.where(subject_token: request.subject_token).order(:occurred_at).pluck(:event_name, :source, :event_properties, :occurred_at).map do |row|
          {
            event_name: row[0],
            source: row[1],
            properties: row[2],
            occurred_at: row[3]
          }
        end
      }

      # Replace this with blob/object storage upload in production.
      tmp_path = Rails.root.join("tmp", "analytics-export-#{request.id}.json")
      File.write(tmp_path, JSON.pretty_generate(payload))

      request.update!(
        status: "completed",
        completed_at: Time.current,
        result_location: tmp_path.to_s
      )

      tmp_path
    rescue StandardError
      request.update!(status: "failed") if request&.persisted?
      raise
    end
  end
end
