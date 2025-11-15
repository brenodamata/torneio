class CreateTeamPlayers < ActiveRecord::Migration[8.1]
  def change
    create_table :team_players do |t|
      t.references :team, null: false, foreign_key: true
      t.references :player, null: false, foreign_key: true
      t.string :position # 'left' or 'right'

      t.timestamps
    end

    add_index :team_players, [:team_id, :player_id], unique: true
    add_index :team_players, [:team_id, :position], unique: true
  end
end
