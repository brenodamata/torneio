class CreateTeams < ActiveRecord::Migration[8.1]
  def change
    create_table :teams do |t|
      t.references :tournament, null: false, foreign_key: true
      t.string :name # Optional team name
      t.string :status, default: 'active' # active, withdrawn, disqualified

      t.timestamps
    end
  end
end
