class MatchSchedule < ApplicationRecord
  # Polymorphic association - can schedule GroupMatch, BracketMatch, or RepechageMatch
  belongs_to :match, polymorphic: true
  belongs_to :court

  # Validations
  validates :scheduled_start, presence: true
  validates :status, presence: true, inclusion: { in: %w[scheduled in_progress completed cancelled delayed] }
  validates :match_id, uniqueness: { scope: :match_type }
  validate :no_court_double_booking
  validate :no_team_double_booking

  private

  def no_court_double_booking
    return unless scheduled_start.present? && scheduled_end.present?

    overlapping = MatchSchedule.where(court: court)
                               .where.not(id: id)
                               .where("scheduled_start < ? AND scheduled_end > ?", scheduled_end, scheduled_start)

    if overlapping.exists?
      errors.add(:base, "Court is already booked for this time")
    end
  end

  def no_team_double_booking
    # This would need to check if any player in the teams is scheduled elsewhere
    # Implementation would be more complex, checking team players
    # Skipping for now as it requires accessing match-specific team data
  end
end
