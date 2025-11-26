class RemoveTournamentFromPlayers < ActiveRecord::Migration[8.1]
  def up
    # First, handle any duplicate player names across tournaments
    # We'll merge duplicates by keeping the first occurrence
    execute <<-SQL
      DELETE FROM players
      WHERE id NOT IN (
        SELECT MIN(id)
        FROM players
        GROUP BY name
      )
    SQL
    
    # Remove the foreign key constraint
    remove_foreign_key :players, :tournaments
    
    # Remove the index on tournament_id and name
    remove_index :players, name: "index_players_on_tournament_id_and_name"
    
    # Remove the index on tournament_id
    remove_index :players, name: "index_players_on_tournament_id"
    
    # Remove the tournament_id column
    remove_column :players, :tournament_id
    
    # Add a unique index on name
    add_index :players, :name, unique: true
  end
  
  def down
    # Add tournament_id column back (default to 1 for existing records)
    add_column :players, :tournament_id, :integer
    
    # Set a default tournament_id for existing players
    # You may need to adjust this based on your data
    execute "UPDATE players SET tournament_id = 1 WHERE tournament_id IS NULL"
    
    # Make the column NOT NULL
    change_column_null :players, :tournament_id, false
    
    # Add indexes back
    add_index :players, :tournament_id
    add_index :players, [:tournament_id, :name]
    
    # Remove the unique index on name
    remove_index :players, :name
    
    # Add foreign key back
    add_foreign_key :players, :tournaments
  end
end
