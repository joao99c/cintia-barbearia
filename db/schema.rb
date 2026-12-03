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

ActiveRecord::Schema[8.1].define(version: 2026_12_02_000007) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "btree_gist"
  enable_extension "pg_catalog.plpgsql"

  create_table "bookings", force: :cascade do |t|
    t.bigint "client_id", null: false
    t.bigint "user_id", null: false
    t.bigint "service_id", null: false
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.string "status", default: "pending", null: false
    t.string "source", default: "online", null: false
    t.integer "price_cents", default: 0, null: false
    t.string "token", null: false
    t.datetime "hold_expires_at"
    t.datetime "confirmed_at"
    t.datetime "cancelled_at"
    t.text "notes"
    t.string "calendar_event_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "reminder_sent_at"
    t.index ["client_id"], name: "index_bookings_on_client_id"
    t.index ["service_id"], name: "index_bookings_on_service_id"
    t.index ["status", "starts_at"], name: "index_bookings_on_status_and_starts_at"
    t.index ["token"], name: "index_bookings_on_token", unique: true
    t.index ["user_id", "starts_at"], name: "index_bookings_on_user_id_and_starts_at"
    t.index ["user_id"], name: "index_bookings_on_user_id"
    t.exclusion_constraint "user_id WITH =, tsrange(starts_at, ends_at) WITH &&", where: "(status)::text = ANY ((ARRAY['pending'::character varying, 'confirmed'::character varying])::text[])", using: :gist, name: "bookings_no_overlap"
  end

  create_table "businesses", force: :cascade do |t|
    t.string "name", null: false
    t.string "tagline"
    t.string "phone"
    t.string "email"
    t.string "address"
    t.string "instagram"
    t.string "time_zone", default: "Lisbon", null: false
    t.integer "slot_interval_minutes", default: 15, null: false
    t.integer "min_notice_minutes", default: 60, null: false
    t.integer "max_days_ahead", default: 60, null: false
    t.integer "cancellation_notice_hours", default: 24, null: false
    t.integer "hold_minutes", default: 10, null: false
    t.integer "buffer_minutes", default: 0, null: false
    t.boolean "require_verification", default: true, null: false
    t.string "verification_channel", default: "sms", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "calendar_connections", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "provider", default: "google", null: false
    t.string "account_email"
    t.string "calendar_id", default: "primary", null: false
    t.text "access_token"
    t.text "refresh_token"
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_calendar_connections_on_user_id", unique: true
  end

  create_table "clients", force: :cascade do |t|
    t.string "name", null: false
    t.string "phone", null: false
    t.string "email"
    t.datetime "phone_verified_at"
    t.datetime "blocked_at"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["phone"], name: "index_clients_on_phone", unique: true
  end

  create_table "service_assignments", force: :cascade do |t|
    t.bigint "service_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["service_id", "user_id"], name: "index_service_assignments_on_service_id_and_user_id", unique: true
    t.index ["service_id"], name: "index_service_assignments_on_service_id"
    t.index ["user_id"], name: "index_service_assignments_on_user_id"
  end

  create_table "service_categories", force: :cascade do |t|
    t.string "name", null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "services", force: :cascade do |t|
    t.bigint "service_category_id", null: false
    t.string "name", null: false
    t.text "description"
    t.integer "duration_minutes", null: false
    t.integer "price_cents", default: 0, null: false
    t.integer "position", default: 0, null: false
    t.boolean "active", default: true, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["service_category_id"], name: "index_services_on_service_category_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "time_offs", force: :cascade do |t|
    t.bigint "user_id"
    t.datetime "starts_at", null: false
    t.datetime "ends_at", null: false
    t.string "kind", default: "vacation", null: false
    t.string "note"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["starts_at", "ends_at"], name: "index_time_offs_on_starts_at_and_ends_at"
    t.index ["user_id"], name: "index_time_offs_on_user_id"
    t.check_constraint "ends_at > starts_at", name: "time_offs_order"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.string "role", default: "barber", null: false
    t.string "phone"
    t.text "bio"
    t.string "photo_path"
    t.string "color", default: "#0a0a0a", null: false
    t.boolean "bookable", default: true, null: false
    t.boolean "active", default: true, null: false
    t.integer "position", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  create_table "verification_codes", force: :cascade do |t|
    t.bigint "booking_id", null: false
    t.string "channel", null: false
    t.string "destination", null: false
    t.string "code_digest", null: false
    t.integer "attempts", default: 0, null: false
    t.datetime "expires_at", null: false
    t.datetime "consumed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["booking_id"], name: "index_verification_codes_on_booking_id"
    t.index ["destination", "created_at"], name: "index_verification_codes_on_destination_and_created_at"
  end

  create_table "working_hours", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "wday", null: false
    t.integer "starts_minute", null: false
    t.integer "ends_minute", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "wday"], name: "index_working_hours_on_user_id_and_wday"
    t.index ["user_id"], name: "index_working_hours_on_user_id"
    t.check_constraint "ends_minute > starts_minute", name: "working_hours_order"
    t.check_constraint "wday >= 0 AND wday <= 6", name: "working_hours_wday"
  end

  add_foreign_key "bookings", "clients"
  add_foreign_key "bookings", "services"
  add_foreign_key "bookings", "users"
  add_foreign_key "calendar_connections", "users"
  add_foreign_key "service_assignments", "services"
  add_foreign_key "service_assignments", "users"
  add_foreign_key "services", "service_categories"
  add_foreign_key "sessions", "users"
  add_foreign_key "time_offs", "users"
  add_foreign_key "verification_codes", "bookings"
  add_foreign_key "working_hours", "users"
end
