class CreateCategories < ActiveRecord::Migration[8.1]
  def change
    create_table :categories do |t|
      t.references :tournament, null: false, foreign_key: true
      t.string :name, null: false # Master, Iniciantes, A, B, C, Misto, Pro
      t.integer :day_number, null: false # 1 or 2
      t.integer :num_teams, null: false # e.g., 12 or 8
      t.string :format_type, null: false # groups_knockout, mixed_split_AB, double_elim
      t.integer :display_order
      t.string :status, default: 'draft' # draft, groups_in_progress, knockout_in_progress, completed

      # Group stage config
      t.integer :num_groups # e.g., 4
      t.integer :group_size # e.g., 3
      t.boolean :repechage_enabled, default: false

      # Knockout config
      t.string :knockout_type # single_elim, double_elim
      t.boolean :third_place_match, default: true

      # Advanced rules
      t.json :advancement_rules, default: {} # JSON rules for who advances from groups
      t.json :tiebreak_rules, default: {} # head_to_head, points_diff, etc.
      t.json :special_logic, default: {} # For Misto split, etc.
      t.text :schedule_notes

      t.timestamps
    end

    add_index :categories, [:tournament_id, :name], unique: true
    add_index :categories, :day_number
    add_index :categories, :display_order
  end
end
