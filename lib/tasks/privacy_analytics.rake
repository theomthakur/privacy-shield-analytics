namespace :privacy_analytics do
  desc "Delete expired raw analytics events"
  task enforce_retention: :environment do
    result = PrivacyAnalytics::EnforceRetention.call
    puts "Retention result: #{result.inspect}"
  end

  desc "Generate daily aggregate analytics rollups"
  task :generate_daily_rollups, [:date] => :environment do |_, args|
    date = args[:date] ? Date.parse(args[:date]) : Date.yesterday
    result = PrivacyAnalytics::GenerateDailyRollups.call(date: date)
    puts "Rollup result: #{result.inspect}"
  end

  desc "Process pending export requests"
  task process_export_requests: :environment do
    ids = AnalyticsExportRequest.where(status: "pending").pluck(:id)
    ids.each { |id| PrivacyAnalytics::ProcessExportRequestJob.perform_later(id) }
    puts "Enqueued export jobs: #{ids.length}"
  end

  desc "Process pending deletion requests"
  task process_deletion_requests: :environment do
    ids = AnalyticsDeletionRequest.where(status: "pending").pluck(:id)
    ids.each { |id| PrivacyAnalytics::ProcessDeletionRequestJob.perform_later(id) }
    puts "Enqueued deletion jobs: #{ids.length}"
  end

  desc "Process pending warehouse deletion markers"
  task :process_warehouse_deletion_markers, [:limit] => :environment do |_, args|
    limit = args[:limit]&.to_i || 500
    result = PrivacyAnalytics::ProcessWarehouseDeletionMarkers.call(limit: limit)
    puts "Warehouse marker processing: #{result.inspect}"
  end

  desc "Run full local pipeline demo"
  task demo_e2e: :environment do
    token = PrivacyAnalytics::IngestEvent.call(
      identity_type: "user_id",
      identity_value: "demo-user-1",
      event_name: "project_opened",
      source: "web",
      ingest_idempotency_key: "demo-ingest-#{Time.current.to_i}",
      properties: { page: "dashboard", feature: "insights", email: "redacted@example.com" }
    )

    rollup = PrivacyAnalytics::GenerateDailyRollups.call(date: Date.current)

    export_request = AnalyticsExportRequest.create!(
      subject_token: token,
      request_idempotency_key: "demo-export-#{Time.current.to_i}",
      status: "pending",
      requested_at: Time.current
    )
    PrivacyAnalytics::ExportSubjectData.call(export_request.id)

    deletion_request = AnalyticsDeletionRequest.create!(
      subject_token: token,
      request_idempotency_key: "demo-delete-#{Time.current.to_i}",
      status: "pending",
      requested_at: Time.current
    )
    PrivacyAnalytics::DeleteSubjectData.call(deletion_request.id)

    marker_result = PrivacyAnalytics::ProcessWarehouseDeletionMarkers.call

    puts "Demo complete"
    puts "subject_token: #{token}"
    puts "rollup: #{rollup.inspect}"
    puts "export_status: #{AnalyticsExportRequest.find(export_request.id).status}"
    puts "deletion_status: #{AnalyticsDeletionRequest.find(deletion_request.id).status}"
    puts "warehouse_marker_result: #{marker_result.inspect}"
  end
end
