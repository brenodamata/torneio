class Category < ApplicationRecord
  # Associations
  belongs_to :tournament
  has_many :team_category_registrations, dependent: :destroy
  has_many :teams, through: :team_category_registrations
  has_many :groups, dependent: :destroy
  has_many :brackets, dependent: :destroy
  has_many :repechage_matches, dependent: :destroy

  # Validations
  validates :name, presence: true, uniqueness: { scope: :tournament_id }
  validates :day_number, presence: true, inclusion: { in: [1, 2] }
  validates :num_teams, presence: true, numericality: { greater_than: 0 }
  validates :format_type, presence: true, inclusion: { in: %w[groups_knockout mixed_split_AB double_elim] }
  validates :status, presence: true, inclusion: { in: %w[draft groups_in_progress knockout_in_progress completed] }
end
