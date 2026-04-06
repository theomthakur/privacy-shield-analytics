class CreateAnalyticsIdentities < ActiveRecord::Migration[7.1]
  def change
    create_table :analytics_identities do |t|
      t.string :subject_token, null: false
      t.string :identity_type, null: false # user_id, email_hash, device_id
      t.string :identity_value_hash, null: false
      t.datetime :last_seen_at

      t.timestamps
    end

    add_index :analytics_identities, :subject_token
    add_index :analytics_identities, [:identity_type, :identity_value_hash], unique: true, name: "idx_ai_identity_lookup"
  end
end
