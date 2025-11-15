class CreateMatchSchedules < ActiveRecord::Migration[8.1]
  def change
    create_table :match_schedules do |t|
      # Polymorphic - can schedule GroupMatch, BracketMatch, or RepechageMatch
      t.references :match, polymorphic: true, null: false

      t.references :court, null: false, foreign_key: true
      t.datetime :scheduled_start, null: false
      t.datetime :scheduled_end
      t.datetime :actual_start
      t.datetime :actual_end

      t.integer :estimated_duration_minutes, default: 30
      t.string :status, default: 'scheduled' # scheduled, in_progress, completed, cancelled, delayed

      t.text :notes

      t.timestamps
    end

    add_index :match_schedules, [:match_type, :match_id], unique: true
    add_index :match_schedules, [:court_id, :scheduled_start]
    add_index :match_schedules, :status
  end
end
