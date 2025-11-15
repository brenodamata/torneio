class CreateBracketMatches < ActiveRecord::Migration[8.1]
  def change
    create_table :bracket_matches do |t|
      t.references :bracket, null: false, foreign_key: true

      t.string :round_name # Quarter-finals, Semi-finals, Final, Third Place
      t.integer :round_number # 1, 2, 3, etc.
      t.integer :match_number # Position in round

      t.references :team_1, foreign_key: { to_table: :teams }
      t.references :team_2, foreign_key: { to_table: :teams }

      t.integer :team_1_score
      t.integer :team_2_score
      t.references :winner, foreign_key: { to_table: :teams }
      t.references :loser, foreign_key: { to_table: :teams }

      # For double elimination
      t.string :bracket_side # 'winners', 'losers', 'grand_final'

      # Links to next matches
      t.references :winner_next_match, foreign_key: { to_table: :bracket_matches }
      t.references :loser_next_match, foreign_key: { to_table: :bracket_matches }

      t.string :status, default: 'pending' # pending, ready, in_progress, completed
      t.datetime :scheduled_at
      t.datetime :started_at
      t.datetime :completed_at

      t.text :notes

      t.timestamps
    end

    add_index :bracket_matches, [:round_number, :match_number]
    add_index :bracket_matches, :status
  end
end
