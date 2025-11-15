class CreateAuditLogs < ActiveRecord::Migration[8.1]
  def change
    create_table :audit_logs do |t|
      t.references :tournament, null: false, foreign_key: true
      t.references :user, foreign_key: true

      t.string :action, null: false # create, update, delete, override
      t.string :resource_type # Team, Match, Bracket, etc.
      t.bigint :resource_id

      t.json :changes, default: {} # Before/after data
      t.text :notes
      t.string :ip_address

      t.timestamps
    end

    add_index :audit_logs, [:tournament_id, :created_at]
    add_index :audit_logs, [:resource_type, :resource_id]
  end
end
