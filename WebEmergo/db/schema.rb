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

ActiveRecord::Schema[8.1].define(version: 2026_11_29_200100) do
  create_table "games", force: :cascade do |t|
    t.integer "host_id", null: false
    t.integer "guest_id", null: false
    t.string "status", default: "pending", null: false
    t.string "result"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["guest_id"], name: "index_games_on_guest_id"
    t.index ["host_id"], name: "index_games_on_host_id"
  end

  create_table "moves", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "seq", null: false
    t.string "kind", null: false
    t.string "color", null: false
    t.integer "from_row"
    t.integer "from_col"
    t.integer "to_row", null: false
    t.integer "to_col", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["game_id", "seq"], name: "index_moves_on_game_id_and_seq", unique: true
    t.index ["game_id"], name: "index_moves_on_game_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "username"
    t.string "password"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "games", "users", column: "guest_id"
  add_foreign_key "games", "users", column: "host_id"
  add_foreign_key "moves", "games"
end
