class Category < ApplicationRecord
  # Associations
  belongs_to :tournament
  has_many :team_category_registrations, dependent: :destroy
  has_many :teams, through: :team_category_registrations
  has_many :groups, dependent: :destroy
  has_many :brackets, dependent: :destroy
  has_many :repechage_matches, dependent: :destroy

  # State machine constants
  STATUSES = %w[
    draft
    registration_open
    registration_closed
    groups_in_progress
    groups_complete
    repechage_in_progress
    repechage_complete
    knockout_in_progress
    completed
  ].freeze

  # Validations
  validates :name, presence: true, uniqueness: { scope: :tournament_id }
  validates :day_number, presence: true, inclusion: { in: [1, 2] }
  validates :num_teams, presence: true, numericality: { greater_than: 0 }
  validates :format_type, presence: true, inclusion: { in: %w[groups_knockout mixed_split_AB double_elim] }
  validates :status, presence: true, inclusion: { in: STATUSES }

  # State helper methods
  def draft?
    status == "draft"
  end

  def registration_open?
    status == "registration_open"
  end

  def registration_closed?
    status == "registration_closed"
  end

  def groups_in_progress?
    status == "groups_in_progress"
  end

  def groups_complete?
    status == "groups_complete"
  end

  def repechage_in_progress?
    status == "repechage_in_progress"
  end

  def repechage_complete?
    status == "repechage_complete"
  end

  def knockout_in_progress?
    status == "knockout_in_progress"
  end

  def completed?
    status == "completed"
  end

  # Determine the next phase based on current status
  def next_phase
    case status
    when "draft"
      "registration_open"
    when "registration_open"
      "registration_closed"
    when "registration_closed"
      "groups_in_progress"
    when "groups_in_progress"
      "groups_complete"
    when "groups_complete"
      needs_repechage? ? "repechage_in_progress" : "knockout_in_progress"
    when "repechage_in_progress"
      "repechage_complete"
    when "repechage_complete"
      "knockout_in_progress"
    when "knockout_in_progress"
      "completed"
    else
      nil
    end
  end

  # Determine if this category format requires repechage
  def needs_repechage?
    format_type == "groups_knockout"
  end

  # Determine if this category format has groups
  def has_groups?
    %w[groups_knockout mixed_split_AB].include?(format_type)
  end

  # Check if category can advance to next phase
  def can_advance?
    case status
    when "draft", "registration_open"
      true # Always can advance from early phases
    when "registration_closed"
      teams.count >= 2 # Need at least 2 teams to start
    when "groups_in_progress"
      all_group_matches_complete?
    when "groups_complete"
      true # Can always advance from groups_complete
    when "repechage_in_progress"
      all_repechage_matches_complete?
    when "repechage_complete"
      true # Can always advance from repechage_complete
    when "knockout_in_progress"
      all_bracket_matches_complete?
    when "completed"
      false # Already completed, can't advance
    else
      false
    end
  end

  # Advance to the next phase
  def advance_phase!
    return false unless can_advance?

    next_status = next_phase
    return false if next_status.nil?

    update(status: next_status)
  end

  # Human-readable phase name
  def phase_name
    case status
    when "draft"
      "Draft"
    when "registration_open"
      "Registration Open"
    when "registration_closed"
      "Registration Closed"
    when "groups_in_progress"
      "Group Stage"
    when "groups_complete"
      "Groups Complete"
    when "repechage_in_progress"
      "Repechage Stage"
    when "repechage_complete"
      "Repechage Complete"
    when "knockout_in_progress"
      "Knockout Stage"
    when "completed"
      "Completed"
    else
      "Unknown"
    end
  end

  # Get next action for the admin
  def next_action_message
    case status
    when "draft"
      "Open registration to allow teams to register"
    when "registration_open"
      "Close registration when all teams are registered"
    when "registration_closed"
      if teams.count < 2
        "Add at least 2 teams before starting groups"
      else
        has_groups? ? "Generate groups to begin tournament" : "Generate bracket to begin tournament"
      end
    when "groups_in_progress"
      "Complete all group matches (#{completed_group_matches_count}/#{total_group_matches_count})"
    when "groups_complete"
      needs_repechage? ? "Generate repechage matches" : "Generate knockout bracket"
    when "repechage_in_progress"
      "Complete all repechage matches (#{completed_repechage_matches_count}/#{total_repechage_matches_count})"
    when "repechage_complete"
      "Generate knockout bracket"
    when "knockout_in_progress"
      "Complete all bracket matches (#{completed_bracket_matches_count}/#{total_bracket_matches_count})"
    when "completed"
      "Tournament category complete!"
    else
      "Unknown phase"
    end
  end

  # Count methods for progress tracking
  def total_group_matches_count
    groups.sum { |g| g.group_matches.count }
  end

  def completed_group_matches_count
    groups.sum { |g| g.group_matches.where.not(team_1_score: nil, team_2_score: nil).count }
  end

  def total_repechage_matches_count
    repechage_matches.count
  end

  def completed_repechage_matches_count
    repechage_matches.where.not(team_1_score: nil, team_2_score: nil).count
  end

  def total_bracket_matches_count
    brackets.sum { |b| b.bracket_matches.count }
  end

  def completed_bracket_matches_count
    brackets.sum { |b| b.bracket_matches.where.not(team_1_score: nil, team_2_score: nil).count }
  end

  private

  # Check if all group matches are complete
  def all_group_matches_complete?
    return true unless has_groups?
    return false if groups.empty?

    total = groups.sum { |g| g.group_matches.count }
    return false if total.zero?

    completed = groups.sum { |g| g.group_matches.where.not(team_1_score: nil, team_2_score: nil).count }
    completed == total
  end

  # Check if all repechage matches are complete
  def all_repechage_matches_complete?
    return true unless needs_repechage?
    return false if repechage_matches.empty?

    repechage_matches.where(team_1_score: nil).or(repechage_matches.where(team_2_score: nil)).empty?
  end

  # Check if all bracket matches are complete
  def all_bracket_matches_complete?
    return false if brackets.empty?

    all_matches = brackets.flat_map(&:bracket_matches)
    return false if all_matches.empty?

    all_matches.all? { |m| m.team_1_score.present? && m.team_2_score.present? }
  end
end
