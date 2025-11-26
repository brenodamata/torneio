class Player < ApplicationRecord
  # Associations
  has_many :team_players, dependent: :destroy
  has_many :teams, through: :team_players

  # Validations
  validates :name, presence: true, uniqueness: true
  validates :email, uniqueness: true, allow_blank: true
  
  # Helper method to get tournaments this player has participated in
  def tournaments
    teams.includes(:tournament).map(&:tournament).uniq
  end
end
