class TeamCategoryRegistration < ApplicationRecord
  # Associations
  belongs_to :team
  belongs_to :category

  # Validations
  validates :team_id, uniqueness: { scope: :category_id }
  validates :status, presence: true, inclusion: { in: %w[registered confirmed withdrawn] }
end
