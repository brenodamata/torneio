class BracketAdvancementService
  def initialize(bracket_match)
    @match = bracket_match
    @bracket = bracket_match.bracket
  end

  def call
    return { success: false, message: "Match is already completed" } if @match.completed_at.present?
    return { success: false, message: "Both teams and scores required" } unless valid_completion?

    ActiveRecord::Base.transaction do
      determine_and_set_winner
      mark_match_completed
      advance_winner_to_next_match
      advance_loser_to_next_match if @match.loser_next_match.present?
      check_and_complete_bracket
    end

    { success: true, match: @match, bracket_complete: bracket_complete? }
  rescue StandardError => e
    { success: false, message: e.message }
  end

  def advance_bye
    ActiveRecord::Base.transaction do
      advance_winner_to_next_match
      check_and_complete_bracket
    end
  end

  private

  def valid_completion?
    @match.team_1_id.present? &&
      @match.team_2_id.present? &&
      @match.team_1_score.present? &&
      @match.team_2_score.present? &&
      @match.team_1_score != @match.team_2_score # No ties allowed
  end

  def determine_and_set_winner
    if @match.team_1_score > @match.team_2_score
      @match.winner = @match.team_1
      @match.loser = @match.team_2
    else
      @match.winner = @match.team_2
      @match.loser = @match.team_1
    end
  end

  def mark_match_completed
    @match.status = 'completed'
    @match.completed_at = Time.current
    @match.save!
  end

  def advance_winner_to_next_match
    return unless @match.winner_next_match.present?

    next_match = @match.winner_next_match

    # Determine which position the winner should take in the next match
    # The first match in a pair goes to team_1, second goes to team_2
    if position_in_next_match == 1
      next_match.update!(team_1: @match.winner)
    else
      next_match.update!(team_2: @match.winner)
    end

    # Check if the opponent is a Bye (Double Bye from previous round)
    check_and_handle_bye_opponent(next_match)

    # If both teams are now set, mark the match as ready
    if next_match.team_1.present? && next_match.team_2.present? && !next_match.completed_at.present?
      next_match.update!(status: 'ready')
    end
  end

  def check_and_handle_bye_opponent(next_match)
    return if next_match.completed_at.present?

    opponent_is_bye = false
    
    # Check feeding matches to see if opponent slot is a Bye
    feeding_matches = BracketMatch.where(winner_next_match: next_match).order(:match_number)
    return unless feeding_matches.count == 2
    
    feeder_1 = feeding_matches.first
    feeder_2 = feeding_matches.last
    
    # Feeder is a bye if it's completed but has no winner (Double Bye)
    feeder_1_is_bye = feeder_1.completed_at.present? && feeder_1.winner_id.nil?
    feeder_2_is_bye = feeder_2.completed_at.present? && feeder_2.winner_id.nil?

    if next_match.team_1.present? && next_match.team_2.nil? && feeder_2_is_bye
       # We are Team 1, Opponent (Team 2) is Bye
       next_match.update!(winner: next_match.team_1, status: 'completed', notes: 'Bye', completed_at: Time.current)
       opponent_is_bye = true
    elsif next_match.team_2.present? && next_match.team_1.nil? && feeder_1_is_bye
       # We are Team 2, Opponent (Team 1) is Bye
       next_match.update!(winner: next_match.team_2, status: 'completed', notes: 'Bye', completed_at: Time.current)
       opponent_is_bye = true
    end

    if opponent_is_bye
       # Recursively advance
       BracketAdvancementService.new(next_match).advance_bye
    end
  end

  def advance_loser_to_next_match
    return unless @match.loser_next_match.present?

    next_match = @match.loser_next_match

    # For double elimination, losers go to specific positions
    if position_in_loser_bracket == 1
      next_match.update!(team_1: @match.loser)
    else
      next_match.update!(team_2: @match.loser)
    end

    # If both teams are now set, mark the match as ready
    if next_match.team_1.present? && next_match.team_2.present?
      next_match.update!(status: 'ready')
    end
  end

  def position_in_next_match
    # Find all matches that feed into the next match
    feeding_matches = BracketMatch.where(winner_next_match: @match.winner_next_match)
                                   .order(:match_number)

    # Return 1 if this is the first match, 2 if second
    feeding_matches.index(@match) == 0 ? 1 : 2
  end

  def position_in_loser_bracket
    # Similar logic for loser bracket positioning
    feeding_matches = BracketMatch.where(loser_next_match: @match.loser_next_match)
                                   .order(:match_number)

    feeding_matches.index(@match) == 0 ? 1 : 2
  end

  def check_and_complete_bracket
    # If this is the final match (no next match), complete the bracket
    if @match.winner_next_match.nil? && @match.loser_next_match.nil?
      @bracket.update!(status: 'completed')
    end
  end

  def bracket_complete?
    @bracket.reload.status == 'completed'
  end
end
