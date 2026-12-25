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

ActiveRecord::Schema[8.1].define(version: 2026_12_25_000001) do
  create_table "companies", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_companies_on_name", unique: true
  end

  create_table "complaints", force: :cascade do |t|
    t.integer "company_id", null: false
    t.integer "cfpb_id", null: false
    t.date "received_on", null: false
    t.string "state", limit: 2
    t.string "loan_type"
    t.string "issue", null: false
    t.string "response"
    t.boolean "answered_on_time", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cfpb_id"], name: "index_complaints_on_cfpb_id", unique: true
    t.index ["company_id", "received_on"], name: "index_complaints_on_company_id_and_received_on"
    t.index ["issue", "received_on"], name: "index_complaints_on_issue_and_received_on"
    t.index ["received_on"], name: "index_complaints_on_received_on"
    t.index ["state", "received_on"], name: "index_complaints_on_state_and_received_on"
  end

  add_foreign_key "complaints", "companies"
end
