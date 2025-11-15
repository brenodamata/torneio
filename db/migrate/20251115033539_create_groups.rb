class CreateGroups < ActiveRecord::Migration[8.1]
  def change
    create_table :groups do |t|
      t.references :category, null: false, foreign_key: true
      t.string :name, null: false # A, B, C, D
      t.integer :position # Order for display
      t.string :status, default: 'pending' # pending, in_progress, completed

      t.timestamps
    end

    add_index :groups, [:category_id, :name], unique: true
  end
end
