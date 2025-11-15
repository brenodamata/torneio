class Court < ApplicationRecord
  # Associations
  belongs_to :tournament
  has_many :match_schedules, dependent: :destroy

  # Validations
  validates :name, presence: true, uniqueness: { scope: :tournament_id }
  validates :active, inclusion: { in: [true, false] }
end
