module PrivacyAnalytics
  class GenerateDailyRollups
    def self.call(date: Date.yesterday)
      range_start = date.beginning_of_day
      range_end = date.end_of_day

      grouped = AnalyticsEvent.where(occurred_at: range_start..range_end)
                             .group(:event_name, :source)
                             .pluck(:event_name, :source, Arel.sql("COUNT(*)"), Arel.sql("COUNT(DISTINCT subject_token)"))

      grouped.each do |event_name, source, event_count, unique_subject_count|
        AnalyticsDailyRollup.upsert(
          {
            metric_date: date,
            event_name: event_name,
            source: source,
            event_count: event_count,
            unique_subject_count: unique_subject_count,
            created_at: Time.current,
            updated_at: Time.current
          },
          unique_by: :idx_analytics_daily_rollups_unique
        )
      end

      { generated_for_date: date, rows_upserted: grouped.length }
    end
  end
end
