class CreateGroupTeams < ActiveRecord::Migration[8.1]
  def change
    create_table :group_teams do |t|
      t.references :group, null: false, foreign_key: true
      t.references :team, null: false, foreign_key: true
      t.integer :seed # Optional seeding within group

      t.timestamps
    end

    add_index :group_teams, [:group_id, :team_id], unique: true
  end
end
