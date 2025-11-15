class CreateBrackets < ActiveRecord::Migration[8.1]
  def change
    create_table :brackets do |t|
      t.references :category, null: false, foreign_key: true
      t.string :bracket_type, null: false # single_elim, double_elim, repechage
      t.string :sub_category # For Misto: 'A' or 'B'
      t.json :structure, default: {} # JSON representation of bracket tree
      t.string :status, default: 'pending' # pending, in_progress, completed

      t.timestamps
    end

    add_index :brackets, [:category_id, :bracket_type]
    add_index :brackets, [:category_id, :sub_category]
  end
end
