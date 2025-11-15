class Bracket < ApplicationRecord
  # Associations
  belongs_to :category
  has_many :bracket_matches, dependent: :destroy

  # Validations
  validates :bracket_type, presence: true, inclusion: { in: %w[single_elim double_elim repechage] }
  validates :status, presence: true, inclusion: { in: %w[pending in_progress completed] }
end
