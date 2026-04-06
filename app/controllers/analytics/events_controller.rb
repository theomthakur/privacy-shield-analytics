module Analytics
  class EventsController < ApplicationController
    def create
      key = idempotency_key
      return render_missing_idempotency_key if key.blank?

      existed_before = AnalyticsEvent.exists?(source: event_params.fetch(:source), ingest_idempotency_key: key)

      subject_token = PrivacyAnalytics::IngestEvent.call(
        identity_type: event_params.fetch(:identity_type),
        identity_value: event_params.fetch(:identity_value),
        event_name: event_params.fetch(:event_name),
        source: event_params.fetch(:source),
        ingest_idempotency_key: key,
        properties: event_params[:properties] || {},
        occurred_at: parse_occurred_at(event_params[:occurred_at]),
        session_token: event_params[:session_token]
      )

      render json: { subject_token: subject_token, deduplicated: existed_before }, status: (existed_before ? :ok : :created)
    rescue KeyError => e
      render json: { error: "missing_required_param", detail: e.message }, status: :unprocessable_entity
    end

    private

    def event_params
      params.permit(
        :identity_type,
        :identity_value,
        :event_name,
        :source,
        :session_token,
        :occurred_at,
        properties: {}
      )
    end

    def parse_occurred_at(input)
      return Time.current if input.blank?

      Time.zone.parse(input)
    end

    def idempotency_key
      request.headers["Idempotency-Key"].presence || params[:idempotency_key].presence
    end

    def render_missing_idempotency_key
      render json: { error: "missing_idempotency_key" }, status: :unprocessable_entity
    end
  end
end
