class TeamPlayer < ApplicationRecord
  # Associations
  belongs_to :team
  belongs_to :player

  # Validations
  validates :position, presence: true, inclusion: { in: %w[left right] }
  validates :player_id, uniqueness: { scope: :team_id }
  validates :position, uniqueness: { scope: :team_id }
end
