class Tournament < ApplicationRecord
  # Associations
  has_many :categories, dependent: :destroy
  has_many :courts, dependent: :destroy
  has_many :teams, dependent: :destroy
  has_many :audit_logs, dependent: :destroy

  # Validations
  validates :name, presence: true
  validates :start_date, presence: true
  validates :end_date, presence: true
  validates :num_courts, presence: true, numericality: { greater_than: 0 }
  validates :status, presence: true, inclusion: { in: %w[draft active completed cancelled] }
  validate :end_date_after_start_date

  # Get all players participating in this tournament through teams
  def players
    Player.joins(:teams).where(teams: { tournament_id: id }).distinct
  end

  private

  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?

    if end_date < start_date
      errors.add(:end_date, "must be after start date")
    end
  end
end
