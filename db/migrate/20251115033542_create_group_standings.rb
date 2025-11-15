class CreateGroupStandings < ActiveRecord::Migration[8.1]
  def change
    create_table :group_standings do |t|
      t.references :group, null: false, foreign_key: true
      t.references :team, null: false, foreign_key: true

      t.integer :position # Rank within group
      t.integer :matches_played, default: 0
      t.integer :wins, default: 0
      t.integer :losses, default: 0
      t.integer :points, default: 0 # Based on win/loss rules
      t.integer :points_for, default: 0
      t.integer :points_against, default: 0
      t.integer :points_differential, default: 0

      t.json :tiebreak_data, default: {} # Store head-to-head, etc.

      t.timestamps
    end

    add_index :group_standings, [:group_id, :position]
    add_index :group_standings, [:group_id, :team_id], unique: true
  end
end
