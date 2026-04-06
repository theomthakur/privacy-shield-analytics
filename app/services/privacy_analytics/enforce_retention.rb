module PrivacyAnalytics
  class EnforceRetention
    def self.call(now: Time.current)
      deleted = AnalyticsEvent.where("expires_at <= ?", now).delete_all

      {
        raw_events_deleted: deleted,
        evaluated_at: now.iso8601
      }
    end
  end
end
