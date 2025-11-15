class GroupStanding < ApplicationRecord
  # Associations
  belongs_to :group
  belongs_to :team

  # Validations
  validates :team_id, uniqueness: { scope: :group_id }
end
