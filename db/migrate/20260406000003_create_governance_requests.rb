class CreateGovernanceRequests < ActiveRecord::Migration[7.1]
  def change
    create_table :analytics_export_requests do |t|
      t.string :subject_token, null: false
      t.string :status, null: false, default: "pending"
      t.datetime :requested_at, null: false
      t.datetime :completed_at
      t.string :result_location

      t.timestamps
    end

    create_table :analytics_deletion_requests do |t|
      t.string :subject_token, null: false
      t.string :status, null: false, default: "pending"
      t.datetime :requested_at, null: false
      t.datetime :completed_at
      t.json :deletion_report, null: false, default: {}

      t.timestamps
    end

    add_index :analytics_export_requests, :subject_token
    add_index :analytics_export_requests, :status
    add_index :analytics_deletion_requests, :subject_token
    add_index :analytics_deletion_requests, :status
  end
end
