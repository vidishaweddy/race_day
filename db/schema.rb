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

ActiveRecord::Schema[8.0].define(version: 2026_01_17_000003) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "race_participants", force: :cascade do |t|
    t.bigint "race_id", null: false
    t.bigint "student_id", null: false
    t.integer "lane", null: false
    t.integer "final_place"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["race_id", "final_place"], name: "index_race_participants_on_race_id_and_final_place"
    t.index ["race_id", "lane"], name: "index_race_participants_on_race_id_and_lane", unique: true
    t.index ["race_id", "student_id"], name: "index_race_participants_on_race_id_and_student_id", unique: true
    t.index ["race_id"], name: "index_race_participants_on_race_id"
    t.index ["student_id"], name: "index_race_participants_on_student_id"
  end

  create_table "races", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "race_date"
    t.string "status", default: "pending", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["status"], name: "index_races_on_status"
  end

  create_table "students", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_students_on_name"
  end

  add_foreign_key "race_participants", "races"
  add_foreign_key "race_participants", "students"
end
