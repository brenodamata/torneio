class CreateTournaments < ActiveRecord::Migration[8.1]
  def change
    create_table :tournaments do |t|
      t.string :name, null: false
      t.text :description
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.integer :num_courts, default: 1
      t.string :location
      t.string :status, default: 'draft' # draft, active, completed, cancelled
      t.json :settings, default: {}

      t.timestamps
    end

    add_index :tournaments, :status
    add_index :tournaments, :start_date
  end
end
