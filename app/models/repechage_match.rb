class RepechageMatch < ApplicationRecord
  # Associations
  belongs_to :category
  belongs_to :team_1, class_name: "Team"
  belongs_to :team_2, class_name: "Team"
  belongs_to :winner, class_name: "Team", optional: true
  belongs_to :advances_to_match, class_name: "BracketMatch", optional: true
  has_one :match_schedule, as: :match, dependent: :destroy

  # Validations
  validates :status, presence: true, inclusion: { in: %w[pending in_progress completed cancelled] }
  validate :teams_must_be_different
  validate :winner_must_be_one_of_teams

  private

  def teams_must_be_different
    if team_1_id == team_2_id
      errors.add(:base, "Team cannot play against itself")
    end
  end

  def winner_must_be_one_of_teams
    return if winner_id.blank?

    unless [team_1_id, team_2_id].include?(winner_id)
      errors.add(:winner, "must be one of the participating teams")
    end
  end
end
