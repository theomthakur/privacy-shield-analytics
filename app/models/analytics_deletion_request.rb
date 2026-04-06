class AnalyticsDeletionRequest < ApplicationRecord
  self.table_name = "analytics_deletion_requests"

  STATUSES = %w[pending processing completed failed].freeze

  has_many :analytics_warehouse_deletion_markers, dependent: :destroy

  validates :subject_token, presence: true
  validates :request_idempotency_key, presence: true, uniqueness: true
  validates :status, inclusion: { in: STATUSES }
end
