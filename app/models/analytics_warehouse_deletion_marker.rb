class AnalyticsWarehouseDeletionMarker < ApplicationRecord
  self.table_name = "analytics_warehouse_deletion_markers"

  STATUSES = %w[pending processing completed failed].freeze

  belongs_to :analytics_deletion_request

  validates :subject_token, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :emitted_at, presence: true
end
