class AnalyticsExportRequest < ApplicationRecord
  self.table_name = "analytics_export_requests"

  STATUSES = %w[pending processing completed failed].freeze

  validates :subject_token, presence: true
  validates :request_idempotency_key, presence: true, uniqueness: true
  validates :status, inclusion: { in: STATUSES }
end
