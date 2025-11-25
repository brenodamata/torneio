class Team < ApplicationRecord
  # Associations
  belongs_to :tournament
  has_many :team_players, dependent: :destroy
  has_many :players, through: :team_players
  has_many :team_category_registrations, dependent: :destroy
  has_many :categories, through: :team_category_registrations
  has_many :group_teams, dependent: :destroy
  has_many :groups, through: :group_teams

  # Validations
  validates :status, presence: true, inclusion: { in: %w[active withdrawn disqualified] }
  validate :must_have_exactly_two_players

  def to_s
    "#{players.first.name} & #{players.last.name}"
  end

  def name
    "#{players.first.name} & #{players.last.name}"
  rescue NoMethodError
    super
  end

  private

  def must_have_exactly_two_players
    return unless persisted? # Skip on create, enforce on update

    if team_players.count != 2
      errors.add(:base, "Team must have exactly 2 players")
    end
  end
end
