class CreateAnalyticsEvents < ActiveRecord::Migration[7.1]
  def change
    create_table :analytics_events do |t|
      t.string :subject_token, null: false
      t.string :session_token
      t.string :event_name, null: false
      t.string :source, null: false # web, mobile, backend
      t.json :event_properties, null: false, default: {}
      t.datetime :occurred_at, null: false
      t.datetime :expires_at, null: false

      t.timestamps
    end

    add_index :analytics_events, [:event_name, :occurred_at]
    add_index :analytics_events, :subject_token
    add_index :analytics_events, :expires_at
  end
end
