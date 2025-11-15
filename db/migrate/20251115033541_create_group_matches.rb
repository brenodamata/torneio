class CreateGroupMatches < ActiveRecord::Migration[8.1]
  def change
    create_table :group_matches do |t|
      t.references :group, null: false, foreign_key: true
      t.references :team_1, null: false, foreign_key: { to_table: :teams }
      t.references :team_2, null: false, foreign_key: { to_table: :teams }

      t.integer :team_1_score
      t.integer :team_2_score
      t.references :winner, foreign_key: { to_table: :teams }

      t.string :status, default: 'scheduled' # scheduled, in_progress, completed, cancelled
      t.datetime :scheduled_at
      t.datetime :started_at
      t.datetime :completed_at

      t.text :notes

      t.timestamps
    end

    add_index :group_matches, :status
    add_index :group_matches, [:team_1_id, :team_2_id]
  end
end
