class Player < ApplicationRecord
  # Associations
  belongs_to :tournament
  has_many :team_players, dependent: :destroy
  has_many :teams, through: :team_players

  # Validations
  validates :name, presence: true
  validates :name, uniqueness: { scope: :tournament_id }
end
