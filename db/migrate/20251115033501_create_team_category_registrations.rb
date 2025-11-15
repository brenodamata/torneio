class CreateTeamCategoryRegistrations < ActiveRecord::Migration[8.1]
  def change
    create_table :team_category_registrations do |t|
      t.references :team, null: false, foreign_key: true
      t.references :category, null: false, foreign_key: true
      t.datetime :registered_at
      t.string :status, default: 'registered' # registered, confirmed, withdrawn

      t.timestamps
    end

    add_index :team_category_registrations, [:team_id, :category_id], unique: true, name: 'index_team_category_unique'
  end
end
