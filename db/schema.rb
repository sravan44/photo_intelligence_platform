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

ActiveRecord::Schema[8.0].define(version: 2026_04_05_150528) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vector"

  create_table "embeddings", force: :cascade do |t|
    t.bigint "photo_id", null: false
    t.vector "vector", limit: 1536
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["photo_id"], name: "index_embeddings_on_photo_id"
  end

  create_table "photo_storages", force: :cascade do |t|
    t.bigint "photo_id", null: false
    t.integer "provider", default: 0, null: false
    t.string "external_id", null: false
    t.string "bucket_type"
    t.string "bucket_id"
    t.integer "status", default: 0, null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "last_synced_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["metadata"], name: "index_photo_storages_on_metadata", using: :gin
    t.index ["photo_id"], name: "index_photo_storages_on_photo_id"
    t.index ["provider", "external_id"], name: "index_photo_storages_on_provider_and_external_id", unique: true
  end

  create_table "photos", force: :cascade do |t|
    t.string "file_name", null: false
    t.string "content_hash", null: false, comment: "SHA256 hex digest; logical 'hash' from spec"
    t.string "storage_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["content_hash"], name: "index_photos_on_content_hash", unique: true
  end

  create_table "provider_accounts", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.integer "provider", default: 0, null: false
    t.text "access_token_ciphertext"
    t.text "refresh_token_ciphertext"
    t.datetime "expires_at"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["metadata"], name: "index_provider_accounts_on_metadata", using: :gin
    t.index ["user_id", "provider"], name: "index_provider_accounts_on_user_id_and_provider", unique: true
    t.index ["user_id"], name: "index_provider_accounts_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "embeddings", "photos"
  add_foreign_key "photo_storages", "photos"
  add_foreign_key "provider_accounts", "users"
end
