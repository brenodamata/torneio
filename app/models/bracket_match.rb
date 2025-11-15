class BracketMatch < ApplicationRecord
  # Associations
  belongs_to :bracket
  belongs_to :team_1, class_name: "Team", optional: true
  belongs_to :team_2, class_name: "Team", optional: true
  belongs_to :winner, class_name: "Team", optional: true
  belongs_to :loser, class_name: "Team", optional: true
  belongs_to :winner_next_match, class_name: "BracketMatch", optional: true
  belongs_to :loser_next_match, class_name: "BracketMatch", optional: true
  has_one :match_schedule, as: :match, dependent: :destroy

  # Validations
  validates :status, presence: true, inclusion: { in: %w[pending ready in_progress completed] }
  validate :teams_must_be_different, if: -> { team_1_id.present? && team_2_id.present? }
  validate :winner_must_be_one_of_teams, if: -> { winner_id.present? }

  private

  def teams_must_be_different
    if team_1_id == team_2_id
      errors.add(:base, "Team cannot play against itself")
    end
  end

  def winner_must_be_one_of_teams
    unless [team_1_id, team_2_id].include?(winner_id)
      errors.add(:winner, "must be one of the participating teams")
    end
  end
end
