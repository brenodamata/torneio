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

ActiveRecord::Schema[8.1].define(version: 2025_11_15_033733) do
  create_table "audit_logs", force: :cascade do |t|
    t.string "action", null: false
    t.json "changes", default: {}
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.text "notes"
    t.bigint "resource_id"
    t.string "resource_type"
    t.integer "tournament_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id"
    t.index ["resource_type", "resource_id"], name: "index_audit_logs_on_resource_type_and_resource_id"
    t.index ["tournament_id", "created_at"], name: "index_audit_logs_on_tournament_id_and_created_at"
    t.index ["tournament_id"], name: "index_audit_logs_on_tournament_id"
    t.index ["user_id"], name: "index_audit_logs_on_user_id"
  end

  create_table "bracket_matches", force: :cascade do |t|
    t.integer "bracket_id", null: false
    t.string "bracket_side"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "loser_id"
    t.integer "loser_next_match_id"
    t.integer "match_number"
    t.text "notes"
    t.string "round_name"
    t.integer "round_number"
    t.datetime "scheduled_at"
    t.datetime "started_at"
    t.string "status", default: "pending"
    t.integer "team_1_id"
    t.integer "team_1_score"
    t.integer "team_2_id"
    t.integer "team_2_score"
    t.datetime "updated_at", null: false
    t.integer "winner_id"
    t.integer "winner_next_match_id"
    t.index ["bracket_id"], name: "index_bracket_matches_on_bracket_id"
    t.index ["loser_id"], name: "index_bracket_matches_on_loser_id"
    t.index ["loser_next_match_id"], name: "index_bracket_matches_on_loser_next_match_id"
    t.index ["round_number", "match_number"], name: "index_bracket_matches_on_round_number_and_match_number"
    t.index ["status"], name: "index_bracket_matches_on_status"
    t.index ["team_1_id"], name: "index_bracket_matches_on_team_1_id"
    t.index ["team_2_id"], name: "index_bracket_matches_on_team_2_id"
    t.index ["winner_id"], name: "index_bracket_matches_on_winner_id"
    t.index ["winner_next_match_id"], name: "index_bracket_matches_on_winner_next_match_id"
  end

  create_table "brackets", force: :cascade do |t|
    t.string "bracket_type", null: false
    t.integer "category_id", null: false
    t.datetime "created_at", null: false
    t.string "status", default: "pending"
    t.json "structure", default: {}
    t.string "sub_category"
    t.datetime "updated_at", null: false
    t.index ["category_id", "bracket_type"], name: "index_brackets_on_category_id_and_bracket_type"
    t.index ["category_id", "sub_category"], name: "index_brackets_on_category_id_and_sub_category"
    t.index ["category_id"], name: "index_brackets_on_category_id"
  end

  create_table "categories", force: :cascade do |t|
    t.json "advancement_rules", default: {}
    t.datetime "created_at", null: false
    t.integer "day_number", null: false
    t.integer "display_order"
    t.string "format_type", null: false
    t.integer "group_size"
    t.string "knockout_type"
    t.string "name", null: false
    t.integer "num_groups"
    t.integer "num_teams", null: false
    t.boolean "repechage_enabled", default: false
    t.text "schedule_notes"
    t.json "special_logic", default: {}
    t.string "status", default: "draft"
    t.boolean "third_place_match", default: true
    t.json "tiebreak_rules", default: {}
    t.integer "tournament_id", null: false
    t.datetime "updated_at", null: false
    t.index ["day_number"], name: "index_categories_on_day_number"
    t.index ["display_order"], name: "index_categories_on_display_order"
    t.index ["tournament_id", "name"], name: "index_categories_on_tournament_id_and_name", unique: true
    t.index ["tournament_id"], name: "index_categories_on_tournament_id"
  end

  create_table "courts", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.integer "display_order"
    t.string "location"
    t.string "name", null: false
    t.integer "tournament_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tournament_id", "name"], name: "index_courts_on_tournament_id_and_name", unique: true
    t.index ["tournament_id"], name: "index_courts_on_tournament_id"
  end

  create_table "group_matches", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "group_id", null: false
    t.text "notes"
    t.datetime "scheduled_at"
    t.datetime "started_at"
    t.string "status", default: "scheduled"
    t.integer "team_1_id", null: false
    t.integer "team_1_score"
    t.integer "team_2_id", null: false
    t.integer "team_2_score"
    t.datetime "updated_at", null: false
    t.integer "winner_id"
    t.index ["group_id"], name: "index_group_matches_on_group_id"
    t.index ["status"], name: "index_group_matches_on_status"
    t.index ["team_1_id", "team_2_id"], name: "index_group_matches_on_team_1_id_and_team_2_id"
    t.index ["team_1_id"], name: "index_group_matches_on_team_1_id"
    t.index ["team_2_id"], name: "index_group_matches_on_team_2_id"
    t.index ["winner_id"], name: "index_group_matches_on_winner_id"
  end

  create_table "group_standings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "group_id", null: false
    t.integer "losses", default: 0
    t.integer "matches_played", default: 0
    t.integer "points", default: 0
    t.integer "points_against", default: 0
    t.integer "points_differential", default: 0
    t.integer "points_for", default: 0
    t.integer "position"
    t.integer "team_id", null: false
    t.json "tiebreak_data", default: {}
    t.datetime "updated_at", null: false
    t.integer "wins", default: 0
    t.index ["group_id", "position"], name: "index_group_standings_on_group_id_and_position"
    t.index ["group_id", "team_id"], name: "index_group_standings_on_group_id_and_team_id", unique: true
    t.index ["group_id"], name: "index_group_standings_on_group_id"
    t.index ["team_id"], name: "index_group_standings_on_team_id"
  end

  create_table "group_teams", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "group_id", null: false
    t.integer "seed"
    t.integer "team_id", null: false
    t.datetime "updated_at", null: false
    t.index ["group_id", "team_id"], name: "index_group_teams_on_group_id_and_team_id", unique: true
    t.index ["group_id"], name: "index_group_teams_on_group_id"
    t.index ["team_id"], name: "index_group_teams_on_team_id"
  end

  create_table "groups", force: :cascade do |t|
    t.integer "category_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "position"
    t.string "status", default: "pending"
    t.datetime "updated_at", null: false
    t.index ["category_id", "name"], name: "index_groups_on_category_id_and_name", unique: true
    t.index ["category_id"], name: "index_groups_on_category_id"
  end

  create_table "match_schedules", force: :cascade do |t|
    t.datetime "actual_end"
    t.datetime "actual_start"
    t.integer "court_id", null: false
    t.datetime "created_at", null: false
    t.integer "estimated_duration_minutes", default: 30
    t.integer "match_id", null: false
    t.string "match_type", null: false
    t.text "notes"
    t.datetime "scheduled_end"
    t.datetime "scheduled_start", null: false
    t.string "status", default: "scheduled"
    t.datetime "updated_at", null: false
    t.index ["court_id", "scheduled_start"], name: "index_match_schedules_on_court_id_and_scheduled_start"
    t.index ["court_id"], name: "index_match_schedules_on_court_id"
    t.index ["match_type", "match_id"], name: "index_match_schedules_on_match"
    t.index ["match_type", "match_id"], name: "index_match_schedules_on_match_type_and_match_id", unique: true
    t.index ["status"], name: "index_match_schedules_on_status"
  end

  create_table "players", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email"
    t.string "name", null: false
    t.text "notes"
    t.string "phone"
    t.integer "tournament_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tournament_id", "name"], name: "index_players_on_tournament_id_and_name"
    t.index ["tournament_id"], name: "index_players_on_tournament_id"
  end

  create_table "repechage_matches", force: :cascade do |t|
    t.integer "advances_to_match_id"
    t.integer "category_id", null: false
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "match_number"
    t.datetime "scheduled_at"
    t.string "status", default: "pending"
    t.string "sub_category"
    t.integer "team_1_id", null: false
    t.integer "team_1_score"
    t.integer "team_2_id", null: false
    t.integer "team_2_score"
    t.datetime "updated_at", null: false
    t.integer "winner_id"
    t.index ["advances_to_match_id"], name: "index_repechage_matches_on_advances_to_match_id"
    t.index ["category_id", "match_number"], name: "index_repechage_matches_on_category_id_and_match_number"
    t.index ["category_id"], name: "index_repechage_matches_on_category_id"
    t.index ["team_1_id"], name: "index_repechage_matches_on_team_1_id"
    t.index ["team_2_id"], name: "index_repechage_matches_on_team_2_id"
    t.index ["winner_id"], name: "index_repechage_matches_on_winner_id"
  end

  create_table "team_category_registrations", force: :cascade do |t|
    t.integer "category_id", null: false
    t.datetime "created_at", null: false
    t.datetime "registered_at"
    t.string "status", default: "registered"
    t.integer "team_id", null: false
    t.datetime "updated_at", null: false
    t.index ["category_id"], name: "index_team_category_registrations_on_category_id"
    t.index ["team_id", "category_id"], name: "index_team_category_unique", unique: true
    t.index ["team_id"], name: "index_team_category_registrations_on_team_id"
  end

  create_table "team_players", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "player_id", null: false
    t.string "position"
    t.integer "team_id", null: false
    t.datetime "updated_at", null: false
    t.index ["player_id"], name: "index_team_players_on_player_id"
    t.index ["team_id", "player_id"], name: "index_team_players_on_team_id_and_player_id", unique: true
    t.index ["team_id", "position"], name: "index_team_players_on_team_id_and_position", unique: true
    t.index ["team_id"], name: "index_team_players_on_team_id"
  end

  create_table "teams", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name"
    t.string "status", default: "active"
    t.integer "tournament_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tournament_id"], name: "index_teams_on_tournament_id"
  end

  create_table "tournaments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.date "end_date", null: false
    t.string "location"
    t.string "name", null: false
    t.integer "num_courts", default: 1
    t.json "settings", default: {}
    t.date "start_date", null: false
    t.string "status", default: "draft"
    t.datetime "updated_at", null: false
    t.index ["start_date"], name: "index_tournaments_on_start_date"
    t.index ["status"], name: "index_tournaments_on_status"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.string "role", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "audit_logs", "tournaments"
  add_foreign_key "audit_logs", "users"
  add_foreign_key "bracket_matches", "bracket_matches", column: "loser_next_match_id"
  add_foreign_key "bracket_matches", "bracket_matches", column: "winner_next_match_id"
  add_foreign_key "bracket_matches", "brackets"
  add_foreign_key "bracket_matches", "teams", column: "loser_id"
  add_foreign_key "bracket_matches", "teams", column: "team_1_id"
  add_foreign_key "bracket_matches", "teams", column: "team_2_id"
  add_foreign_key "bracket_matches", "teams", column: "winner_id"
  add_foreign_key "brackets", "categories"
  add_foreign_key "categories", "tournaments"
  add_foreign_key "courts", "tournaments"
  add_foreign_key "group_matches", "groups"
  add_foreign_key "group_matches", "teams", column: "team_1_id"
  add_foreign_key "group_matches", "teams", column: "team_2_id"
  add_foreign_key "group_matches", "teams", column: "winner_id"
  add_foreign_key "group_standings", "groups"
  add_foreign_key "group_standings", "teams"
  add_foreign_key "group_teams", "groups"
  add_foreign_key "group_teams", "teams"
  add_foreign_key "groups", "categories"
  add_foreign_key "match_schedules", "courts"
  add_foreign_key "players", "tournaments"
  add_foreign_key "repechage_matches", "bracket_matches", column: "advances_to_match_id"
  add_foreign_key "repechage_matches", "categories"
  add_foreign_key "repechage_matches", "teams", column: "team_1_id"
  add_foreign_key "repechage_matches", "teams", column: "team_2_id"
  add_foreign_key "repechage_matches", "teams", column: "winner_id"
  add_foreign_key "team_category_registrations", "categories"
  add_foreign_key "team_category_registrations", "teams"
  add_foreign_key "team_players", "players"
  add_foreign_key "team_players", "teams"
  add_foreign_key "teams", "tournaments"
end
