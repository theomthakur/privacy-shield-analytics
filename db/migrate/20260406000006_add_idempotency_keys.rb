class AddIdempotencyKeys < ActiveRecord::Migration[7.1]
  class MigrationEvent < ApplicationRecord
    self.table_name = "analytics_events"
  end

  class MigrationExportRequest < ApplicationRecord
    self.table_name = "analytics_export_requests"
  end

  class MigrationDeletionRequest < ApplicationRecord
    self.table_name = "analytics_deletion_requests"
  end

  def up
    add_column :analytics_events, :ingest_idempotency_key, :string
    add_column :analytics_export_requests, :request_idempotency_key, :string
    add_column :analytics_deletion_requests, :request_idempotency_key, :string

    MigrationEvent.reset_column_information
    MigrationExportRequest.reset_column_information
    MigrationDeletionRequest.reset_column_information

    MigrationEvent.find_each { |row| row.update_columns(ingest_idempotency_key: "legacy-event-#{row.id}") }
    MigrationExportRequest.find_each { |row| row.update_columns(request_idempotency_key: "legacy-export-#{row.id}") }
    MigrationDeletionRequest.find_each { |row| row.update_columns(request_idempotency_key: "legacy-delete-#{row.id}") }

    change_column_null :analytics_events, :ingest_idempotency_key, false
    change_column_null :analytics_export_requests, :request_idempotency_key, false
    change_column_null :analytics_deletion_requests, :request_idempotency_key, false

    add_index :analytics_events, [:source, :ingest_idempotency_key], unique: true, name: "idx_analytics_events_idempotency"
    add_index :analytics_export_requests, :request_idempotency_key, unique: true, name: "idx_analytics_export_requests_idempotency"
    add_index :analytics_deletion_requests, :request_idempotency_key, unique: true, name: "idx_analytics_deletion_requests_idempotency"
  end

  def down
    remove_index :analytics_events, name: "idx_analytics_events_idempotency"
    remove_index :analytics_export_requests, name: "idx_analytics_export_requests_idempotency"
    remove_index :analytics_deletion_requests, name: "idx_analytics_deletion_requests_idempotency"

    remove_column :analytics_events, :ingest_idempotency_key
    remove_column :analytics_export_requests, :request_idempotency_key
    remove_column :analytics_deletion_requests, :request_idempotency_key
  end
end
