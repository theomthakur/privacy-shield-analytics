module Analytics
  class DeletionRequestsController < ApplicationController
    def create
      subject_token = resolve_subject_token
      key = idempotency_key
      return render_missing_idempotency_key if key.blank?

      request = AnalyticsDeletionRequest.find_by(request_idempotency_key: key)
      if request.present?
        if request.subject_token != subject_token
          return render json: { error: "idempotency_key_conflict" }, status: :conflict
        end

        return render json: { id: request.id, status: request.status, subject_token: request.subject_token, deduplicated: true }, status: :ok
      end

      request = AnalyticsDeletionRequest.create!(
        subject_token: subject_token,
        request_idempotency_key: key,
        status: "pending",
        requested_at: Time.current
      )

      PrivacyAnalytics::ProcessDeletionRequestJob.perform_later(request.id)

      render json: { id: request.id, status: request.status, subject_token: request.subject_token, deduplicated: false }, status: :accepted
    end

    def show
      request = AnalyticsDeletionRequest.find(params[:id])
      render json: {
        id: request.id,
        status: request.status,
        subject_token: request.subject_token,
        requested_at: request.requested_at,
        completed_at: request.completed_at,
        deletion_report: request.deletion_report
      }
    end

    private

    def resolve_subject_token
      return params[:subject_token] if params[:subject_token].present?

      PrivacyAnalytics::Tokenization.subject_token(
        identity_type: params.fetch(:identity_type),
        identity_value: params.fetch(:identity_value)
      )
    end

    def idempotency_key
      request.headers["Idempotency-Key"].presence || params[:idempotency_key].presence
    end

    def render_missing_idempotency_key
      render json: { error: "missing_idempotency_key" }, status: :unprocessable_entity
    end
  end
end
