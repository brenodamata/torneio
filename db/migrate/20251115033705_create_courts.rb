class CreateCourts < ActiveRecord::Migration[8.1]
  def change
    create_table :courts do |t|
      t.references :tournament, null: false, foreign_key: true
      t.string :name, null: false # Court 1, Court 2, etc.
      t.string :location
      t.boolean :active, default: true
      t.integer :display_order

      t.timestamps
    end

    add_index :courts, [:tournament_id, :name], unique: true
  end
end
