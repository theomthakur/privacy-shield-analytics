class CreateAnalyticsDailyRollups < ActiveRecord::Migration[7.1]
  def change
    create_table :analytics_daily_rollups do |t|
      t.date :metric_date, null: false
      t.string :event_name, null: false
      t.string :source, null: false
      t.integer :event_count, null: false, default: 0
      t.integer :unique_subject_count, null: false, default: 0

      t.timestamps
    end

    add_index :analytics_daily_rollups, [:metric_date, :event_name, :source], unique: true, name: "idx_analytics_daily_rollups_unique"
  end
end
