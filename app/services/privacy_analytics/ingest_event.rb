module PrivacyAnalytics
  class IngestEvent
    DEFAULT_RAW_TTL_DAYS = 90

    ALLOWLISTED_PROPERTIES = %w[
      page
      feature
      plan_tier
      experiment_variant
      device_class
      country_code
      duration_ms
      value
    ].freeze

    def self.call(identity_type:, identity_value:, event_name:, source:, properties:, ingest_idempotency_key:, occurred_at: Time.current, session_token: nil)
      existing = AnalyticsEvent.find_by(source: source, ingest_idempotency_key: ingest_idempotency_key)
      return existing.subject_token if existing

      subject_token = Tokenization.subject_token(identity_type: identity_type, identity_value: identity_value)

      AnalyticsIdentity.upsert(
        {
          subject_token: subject_token,
          identity_type: identity_type,
          identity_value_hash: Tokenization.value_hash(identity_value),
          last_seen_at: Time.current,
          created_at: Time.current,
          updated_at: Time.current
        },
        unique_by: :idx_ai_identity_lookup
      )

      AnalyticsEvent.create!(
        subject_token: subject_token,
        session_token: session_token,
        event_name: event_name,
        source: source,
        ingest_idempotency_key: ingest_idempotency_key,
        event_properties: sanitize_properties(properties),
        occurred_at: occurred_at,
        expires_at: occurred_at + DEFAULT_RAW_TTL_DAYS.days
      )

      subject_token
    rescue ActiveRecord::RecordNotUnique
      AnalyticsEvent.find_by!(source: source, ingest_idempotency_key: ingest_idempotency_key).subject_token
    end

    def self.sanitize_properties(properties)
      return {} unless properties.is_a?(Hash)

      properties.transform_keys(&:to_s).slice(*ALLOWLISTED_PROPERTIES)
    end
  end
end
