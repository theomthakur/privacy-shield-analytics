class AnalyticsEvent < ApplicationRecord
  self.table_name = "analytics_events"

  validates :subject_token, presence: true
  validates :event_name, presence: true
  validates :source, presence: true
  validates :ingest_idempotency_key, presence: true, uniqueness: { scope: :source }
  validates :occurred_at, presence: true
  validates :expires_at, presence: true

  scope :active, -> { where("expires_at > ?", Time.current) }
end
