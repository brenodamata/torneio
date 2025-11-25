class Group < ApplicationRecord
  # Associations
  belongs_to :category
  has_many :group_teams, dependent: :destroy
  has_many :teams, through: :group_teams
  has_many :group_matches, dependent: :destroy
  has_many :group_standings, dependent: :destroy

  # Validations
  validates :name, presence: true, uniqueness: { scope: :category_id }
  validates :status, presence: true, inclusion: { in: %w[pending in_progress completed] }

  def to_s
    "#{name} (#{teams.count} teams) - #{category.name}"
  end
end
