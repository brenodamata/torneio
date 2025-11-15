class CreateRepechageMatches < ActiveRecord::Migration[8.1]
  def change
    create_table :repechage_matches do |t|
      t.references :category, null: false, foreign_key: true
      t.string :sub_category # For Misto: 'A' or 'B'

      t.integer :match_number
      t.references :team_1, null: false, foreign_key: { to_table: :teams }
      t.references :team_2, null: false, foreign_key: { to_table: :teams }

      t.integer :team_1_score
      t.integer :team_2_score
      t.references :winner, foreign_key: { to_table: :teams }

      # Link to bracket match this feeds into
      t.references :advances_to_match, foreign_key: { to_table: :bracket_matches }

      t.string :status, default: 'pending'
      t.datetime :scheduled_at
      t.datetime :completed_at

      t.timestamps
    end

    add_index :repechage_matches, [:category_id, :match_number]
  end
end
