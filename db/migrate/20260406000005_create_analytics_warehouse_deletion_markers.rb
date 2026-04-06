class CreateAnalyticsWarehouseDeletionMarkers < ActiveRecord::Migration[7.1]
  def change
    create_table :analytics_warehouse_deletion_markers do |t|
      t.references :analytics_deletion_request, null: false, foreign_key: true, index: { name: "idx_awd_markers_request_id" }
      t.string :subject_token, null: false
      t.string :status, null: false, default: "pending"
      t.datetime :emitted_at, null: false
      t.datetime :processed_at
      t.string :consumer_name
      t.text :error_message

      t.timestamps
    end

    add_index :analytics_warehouse_deletion_markers, :subject_token
    add_index :analytics_warehouse_deletion_markers, :status
  end
end
