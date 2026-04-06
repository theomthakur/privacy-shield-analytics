class AnalyticsIdentity < ApplicationRecord
  self.table_name = "analytics_identities"

  validates :subject_token, presence: true
  validates :identity_type, presence: true
  validates :identity_value_hash, presence: true
end
