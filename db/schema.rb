# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.1].define(version: 2026_04_06_000006) do
  create_table "analytics_daily_rollups", force: :cascade do |t|
    t.date "metric_date", null: false
    t.string "event_name", null: false
    t.string "source", null: false
    t.integer "event_count", default: 0, null: false
    t.integer "unique_subject_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["metric_date", "event_name", "source"], name: "idx_analytics_daily_rollups_unique", unique: true
  end

  create_table "analytics_deletion_requests", force: :cascade do |t|
    t.string "subject_token", null: false
    t.string "status", default: "pending", null: false
    t.datetime "requested_at", null: false
    t.datetime "completed_at"
    t.json "deletion_report", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "request_idempotency_key", null: false
    t.index ["request_idempotency_key"], name: "idx_analytics_deletion_requests_idempotency", unique: true
    t.index ["status"], name: "index_analytics_deletion_requests_on_status"
    t.index ["subject_token"], name: "index_analytics_deletion_requests_on_subject_token"
  end

  create_table "analytics_events", force: :cascade do |t|
    t.string "subject_token", null: false
    t.string "session_token"
    t.string "event_name", null: false
    t.string "source", null: false
    t.json "event_properties", default: {}, null: false
    t.datetime "occurred_at", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "ingest_idempotency_key", null: false
    t.index ["event_name", "occurred_at"], name: "index_analytics_events_on_event_name_and_occurred_at"
    t.index ["expires_at"], name: "index_analytics_events_on_expires_at"
    t.index ["source", "ingest_idempotency_key"], name: "idx_analytics_events_idempotency", unique: true
    t.index ["subject_token"], name: "index_analytics_events_on_subject_token"
  end

  create_table "analytics_export_requests", force: :cascade do |t|
    t.string "subject_token", null: false
    t.string "status", default: "pending", null: false
    t.datetime "requested_at", null: false
    t.datetime "completed_at"
    t.string "result_location"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "request_idempotency_key", null: false
    t.index ["request_idempotency_key"], name: "idx_analytics_export_requests_idempotency", unique: true
    t.index ["status"], name: "index_analytics_export_requests_on_status"
    t.index ["subject_token"], name: "index_analytics_export_requests_on_subject_token"
  end

  create_table "analytics_identities", force: :cascade do |t|
    t.string "subject_token", null: false
    t.string "identity_type", null: false
    t.string "identity_value_hash", null: false
    t.datetime "last_seen_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["identity_type", "identity_value_hash"], name: "idx_ai_identity_lookup", unique: true
    t.index ["subject_token"], name: "index_analytics_identities_on_subject_token"
  end

  create_table "analytics_warehouse_deletion_markers", force: :cascade do |t|
    t.integer "analytics_deletion_request_id", null: false
    t.string "subject_token", null: false
    t.string "status", default: "pending", null: false
    t.datetime "emitted_at", null: false
    t.datetime "processed_at"
    t.string "consumer_name"
    t.text "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["analytics_deletion_request_id"], name: "idx_awd_markers_request_id"
    t.index ["status"], name: "index_analytics_warehouse_deletion_markers_on_status"
    t.index ["subject_token"], name: "index_analytics_warehouse_deletion_markers_on_subject_token"
  end

  add_foreign_key "analytics_warehouse_deletion_markers", "analytics_deletion_requests"
end
