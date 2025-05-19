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

ActiveRecord::Schema[8.0].define(version: 2025_05_19_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "classification_names", force: :cascade do |t|
    t.bigint "classification_id", null: false
    t.string "name", null: false, comment: "分類名"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["classification_id"], name: "index_classification_names_on_classification_id"
    t.index ["name"], name: "index_classification_names_on_name", unique: true, comment: "名前の一意性を保証"
  end

  create_table "classifications", force: :cascade do |t|
    t.string "primary_name", null: false, comment: "主要な分類名（日本語）"
    t.string "primary_scientific_name", null: false, comment: "主要な学名"
    t.text "phylogenetic_tree_file", comment: "系統樹のYAMLデータ"
    t.text "habitat_file", comment: "生息地情報のYAMLデータ"
    t.json "taxonomic_hierarchy", comment: "分類階層構造（ドメインから綱まで）"
    t.json "subclassifications", comment: "下位分類の情報"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["primary_name"], name: "index_classifications_on_primary_name", unique: true, comment: "主要な分類名の一意性を保証"
    t.index ["primary_scientific_name"], name: "index_classifications_on_primary_scientific_name", comment: "主要な学名での検索を高速化"
  end

  create_table "post_images", force: :cascade do |t|
    t.string "image_url"
    t.bigint "post_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["post_id"], name: "index_post_images_on_post_id"
  end

  create_table "posts", force: :cascade do |t|
    t.text "content"
    t.string "location"
    t.string "classification"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_posts_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "uuid", null: false
    t.string "account_id", null: false
    t.string "username", null: false
    t.string "avatar_url"
    t.string "header_url"
    t.string "bio"
    t.boolean "activated", default: false, null: false
    t.boolean "admin", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_users_on_account_id", unique: true
    t.index ["uuid"], name: "index_users_on_uuid", unique: true
  end

  add_foreign_key "classification_names", "classifications"
  add_foreign_key "post_images", "posts"
  add_foreign_key "posts", "users"
end
