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

ActiveRecord::Schema[8.1].define(version: 2026_12_20_010000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "admin_users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "(true)", name: "index_admin_users_single_owner", unique: true
    t.index ["email"], name: "index_admin_users_on_email", unique: true
  end

  create_table "article_comments", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "subject", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["subject", "created_at"], name: "index_article_comments_on_subject_and_created_at"
    t.index ["user_id"], name: "index_article_comments_on_user_id"
  end

  create_table "historical_states", force: :cascade do |t|
    t.bigint "place_id", null: false
    t.string "title"
    t.text "description"
    t.integer "year_from"
    t.integer "year_to"
    t.string "image"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "images", default: [], null: false
    t.boolean "show_preserved", default: false, null: false
    t.boolean "show_lost", default: false, null: false
    t.text "preserved_text"
    t.text "lost_text"
    t.jsonb "preserved_images", default: [], null: false
    t.jsonb "lost_images", default: [], null: false
    t.index ["place_id"], name: "index_historical_states_on_place_id"
  end

  create_table "launch_subscriptions", force: :cascade do |t|
    t.string "email", null: false
    t.datetime "consent_accepted_at", null: false
    t.string "source", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_launch_subscriptions_on_email", unique: true
  end

  create_table "mini_app_journals", force: :cascade do |t|
    t.string "visitor_token", null: false
    t.string "mode", default: "online", null: false
    t.jsonb "completed_stops", default: [], null: false
    t.datetime "signed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["user_id"], name: "index_mini_app_journals_on_user_id", unique: true
    t.index ["visitor_token"], name: "index_mini_app_journals_on_visitor_token", unique: true
  end

  create_table "mini_app_observations", force: :cascade do |t|
    t.bigint "mini_app_journal_id", null: false
    t.string "stop_key", null: false
    t.text "body", null: false
    t.string "photo"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["mini_app_journal_id"], name: "index_mini_app_observations_on_mini_app_journal_id"
  end

  create_table "mini_app_petitions", force: :cascade do |t|
    t.bigint "place_id"
    t.bigint "mini_app_journal_id"
    t.string "seed_key"
    t.string "title", null: false
    t.string "place_name", null: false
    t.string "address", null: false
    t.text "description", null: false
    t.string "petition_url"
    t.integer "demo_supporters_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["mini_app_journal_id"], name: "index_mini_app_petitions_on_mini_app_journal_id"
    t.index ["place_id"], name: "index_mini_app_petitions_on_place_id"
    t.index ["seed_key"], name: "index_mini_app_petitions_on_seed_key", unique: true
  end

  create_table "mini_app_signatures", force: :cascade do |t|
    t.bigint "mini_app_petition_id", null: false
    t.bigint "mini_app_journal_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["mini_app_journal_id"], name: "index_mini_app_signatures_on_mini_app_journal_id"
    t.index ["mini_app_petition_id", "mini_app_journal_id"], name: "index_mini_app_signatures_on_petition_and_journal", unique: true
    t.index ["mini_app_petition_id"], name: "index_mini_app_signatures_on_mini_app_petition_id"
  end

  create_table "petition_drafts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.jsonb "data", default: {}, null: false
    t.jsonb "files", default: [], null: false
    t.integer "step", default: 1, null: false
    t.datetime "submitted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_petition_drafts_on_user_id"
  end

  create_table "places", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.string "address"
    t.decimal "latitude"
    t.decimal "longitude"
    t.integer "year_from"
    t.integer "year_to"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "image"
    t.string "category"
    t.string "founded"
    t.string "architectural_style"
    t.string "architect"
    t.text "sources"
    t.jsonb "photo_images", default: [], null: false
    t.jsonb "map_images", default: [], null: false
    t.jsonb "object_images", default: [], null: false
    t.string "seed_key"
    t.string "article_topic"
    t.string "administrative_area"
    t.string "district"
    t.index ["article_topic"], name: "index_places_on_article_topic"
    t.index ["seed_key"], name: "index_places_on_seed_key", unique: true
  end

  create_table "profile_submissions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "kind", null: false
    t.string "title", null: false
    t.text "description"
    t.string "image"
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_profile_submissions_on_user_id"
  end

  create_table "saved_places", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "place_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["place_id"], name: "index_saved_places_on_place_id"
    t.index ["user_id", "place_id"], name: "index_saved_places_on_user_id_and_place_id", unique: true
    t.index ["user_id"], name: "index_saved_places_on_user_id"
  end

  create_table "saved_routes", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "route_key", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "route_key"], name: "index_saved_routes_on_user_id_and_route_key", unique: true
    t.index ["user_id"], name: "index_saved_routes_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "username", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.integer "session_version", default: 0, null: false
    t.jsonb "notification_preferences", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["username"], name: "index_users_on_username", unique: true
  end

  add_foreign_key "article_comments", "users"
  add_foreign_key "historical_states", "places"
  add_foreign_key "mini_app_journals", "users"
  add_foreign_key "mini_app_observations", "mini_app_journals"
  add_foreign_key "mini_app_petitions", "mini_app_journals"
  add_foreign_key "mini_app_petitions", "places"
  add_foreign_key "mini_app_signatures", "mini_app_journals"
  add_foreign_key "mini_app_signatures", "mini_app_petitions"
  add_foreign_key "petition_drafts", "users"
  add_foreign_key "profile_submissions", "users"
  add_foreign_key "saved_places", "places"
  add_foreign_key "saved_places", "users"
  add_foreign_key "saved_routes", "users"
end
