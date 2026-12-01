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

ActiveRecord::Schema[8.1].define(version: 2026_11_30_022232) do
  create_table "games", force: :cascade do |t|
    t.integer "black_id", null: false
    t.integer "white_id", null: false
    t.string "status", default: "pending", null: false
    t.binary "emergo_data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "inviter_id", null: false
    t.index ["black_id"], name: "index_games_on_black_id"
    t.index ["inviter_id"], name: "index_games_on_inviter_id"
    t.index ["white_id"], name: "index_games_on_white_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "username"
    t.string "password"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "games", "users", column: "black_id"
  add_foreign_key "games", "users", column: "inviter_id"
  add_foreign_key "games", "users", column: "white_id"
end
