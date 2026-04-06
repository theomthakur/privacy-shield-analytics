module Analytics
  class RollupsController < ApplicationController
    def index
      start_date = Date.parse(params.fetch(:start_date))
      end_date = Date.parse(params.fetch(:end_date))

      rows = AnalyticsDailyRollup.where(metric_date: start_date..end_date)
      rows = rows.where(event_name: params[:event_name]) if params[:event_name].present?
      rows = rows.where(source: params[:source]) if params[:source].present?

      render json: rows.order(:metric_date, :event_name, :source).as_json(
        only: %i[metric_date event_name source event_count unique_subject_count]
      )
    rescue KeyError, Date::Error => e
      render json: { error: "invalid_date_range", detail: e.message }, status: :unprocessable_entity
    end
  end
end
