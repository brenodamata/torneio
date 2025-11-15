class CreatePlayers < ActiveRecord::Migration[8.1]
  def change
    create_table :players do |t|
      t.references :tournament, null: false, foreign_key: true
      t.string :name, null: false
      t.string :email
      t.string :phone
      t.text :notes

      t.timestamps
    end

    add_index :players, [:tournament_id, :name]
  end
end
