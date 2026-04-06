class AnalyticsDailyRollup < ApplicationRecord
  self.table_name = "analytics_daily_rollups"

  validates :metric_date, presence: true
  validates :event_name, presence: true
  validates :source, presence: true
end
