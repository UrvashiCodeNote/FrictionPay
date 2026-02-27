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

ActiveRecord::Schema[8.0].define(version: 2026_02_27_161000) do
  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "budgets", force: :cascade do |t|
    t.integer "user_id", null: false
    t.decimal "total_limit", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "current_spent", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "interval_step", precision: 12, scale: 2, default: "500.0", null: false
    t.date "cycle_start_date", null: false
    t.boolean "overspend_alert_sent", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_budgets_on_user_id"
  end

  create_table "expense_transactions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.decimal "amount", precision: 12, scale: 2, null: false
    t.string "merchant"
    t.datetime "occurred_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "source_app", default: "GPay", null: false
    t.index ["source_app"], name: "index_expense_transactions_on_source_app"
    t.index ["user_id", "created_at"], name: "index_expense_transactions_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_expense_transactions_on_user_id"
  end

  create_table "notifications", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "message", null: false
    t.integer "threshold_bucket"
    t.string "notification_type", null: false
    t.boolean "read", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "notification_type", "threshold_bucket"], name: "idx_notifications_uniqueness", unique: true
    t.index ["user_id"], name: "index_notifications_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.decimal "monthly_income", precision: 12, scale: 2, default: "0.0", null: false
    t.decimal "spending_limit", precision: 12, scale: 2, default: "0.0", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "name", default: "", null: false
    t.string "role", default: "user", null: false
    t.string "password_salt", default: "", null: false
    t.string "password_hash", default: "", null: false
    t.string "reset_password_token_digest"
    t.datetime "reset_password_sent_at"
    t.string "upi_id"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token_digest"], name: "index_users_on_reset_password_token_digest"
    t.index ["role"], name: "index_users_on_role"
    t.index ["upi_id"], name: "index_users_on_upi_id", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "budgets", "users"
  add_foreign_key "expense_transactions", "users"
  add_foreign_key "notifications", "users"
end
