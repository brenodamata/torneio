class BracketGeneratorService
  def initialize(category)
    @category = category
  end

  def call
    return { success: false, message: "Bracket already exists" } if @category.brackets.exists?
    return { success: false, message: "Not enough teams" } if @category.teams.count < 2

    ActiveRecord::Base.transaction do
      generate_single_elimination
    end
  rescue StandardError => e
    { success: false, message: e.message }
  end

  private

  def generate_single_elimination
    teams = @category.teams.to_a.shuffle # Random seed for now
    num_teams = teams.size
    bracket_size = next_power_of_two(num_teams)
    
    bracket = Bracket.create!(
      category: @category,
      bracket_type: 'single_elim',
      status: 'pending'
    )

    # Create matches for the first round
    # We need to handle byes if num_teams < bracket_size
    # A standard way is to place byes in the first round.
    # Matches in round 1 = bracket_size / 2
    
    round_1_matches = bracket_size / 2
    matches = []

    # Initialize matches for Round 1
    (1..round_1_matches).each do |i|
      matches << BracketMatch.create!(
        bracket: bracket,
        round_number: 1,
        match_number: i,
        status: 'pending',
        round_name: 'Round 1'
      )
    end

    # Place teams into matches
    # If we have byes, some matches will have only 1 team (who advances automatically)
    # or we structure it so byes are implicit.
    # For simplicity in this v1:
    # We will just fill slots. If a slot is empty, it's a bye.
    
    # Simple filling:
    # Match 1: Team 1 vs Team 2
    # Match 2: Team 3 vs Team 4
    # ...
    
    # Better approach for byes:
    # If 5 teams (size 8):
    # M1: T1 vs T2
    # M2: T3 vs T4
    # M3: T5 vs Bye
    # M4: Bye vs Bye
    # This is getting complicated for a simple service.
    
    # Let's stick to power of 2 for now or just fill sequentially.
    teams.each_with_index do |team, index|
      match_index = index / 2
      match = matches[match_index]
      
      if index.even?
        match.update!(team_1: team)
      else
        match.update!(team_2: team)
      end
    end

    # Advance byes automatically
    matches.each do |match|
      if match.team_1.present? && match.team_2.nil?
        # Bye for Team 1
        match.update!(winner: match.team_1, status: 'completed', notes: 'Bye', completed_at: Time.current)
        # We need next round matches to advance to... 
        # This requires generating the full tree structure first.
      elsif match.team_1.nil? && match.team_2.nil?
         # Empty match (double bye)
         match.update!(status: 'completed', notes: 'Bye', completed_at: Time.current)
      end
    end
    
    # Generate subsequent rounds
    create_next_rounds(bracket, matches)

    { success: true, bracket: bracket }
  end

  def create_next_rounds(bracket, previous_round_matches)
    current_round_matches = previous_round_matches
    round_number = 1

    while current_round_matches.size > 1
      next_round_matches = []
      matches_in_next_round = current_round_matches.size / 2
      
      (1..matches_in_next_round).each do |i|
        next_match = BracketMatch.create!(
          bracket: bracket,
          round_number: round_number + 1,
          match_number: i,
          status: 'pending',
          round_name: (matches_in_next_round == 1 ? 'Final' : "Round #{round_number + 1}")
        )
        next_round_matches << next_match
        
        # Link previous round matches to this one
        m1 = current_round_matches[(i-1)*2]
        m2 = current_round_matches[(i-1)*2 + 1]
        
        m1.update!(winner_next_match: next_match)
        m2.update!(winner_next_match: next_match)
        
        # Determine if feeding matches are byes (completed with no winner)
        m1_is_bye = m1.completed_at.present? && m1.winner_id.nil?
        m2_is_bye = m2.completed_at.present? && m2.winner_id.nil?
        
        # Advance winners if present
        if m1.winner_id.present?
           next_match.update!(team_1: m1.winner)
        end
        if m2.winner_id.present?
           next_match.update!(team_2: m2.winner)
        end
        
        # Handle Double Byes (Bye vs Bye)
        if m1_is_bye && m2_is_bye
           next_match.update!(status: 'completed', notes: 'Bye', completed_at: Time.current)
        end
        
        # Handle Single Byes (Team vs Bye) - ONLY if the team is already present
        if m1.winner_id.present? && m2_is_bye
           next_match.update!(winner: m1.winner, status: 'completed', notes: 'Bye', completed_at: Time.current)
        elsif m2.winner_id.present? && m1_is_bye
           next_match.update!(winner: m2.winner, status: 'completed', notes: 'Bye', completed_at: Time.current)
        end
      end
      
      current_round_matches = next_round_matches
      round_number += 1
    end
  end

  def next_power_of_two(n)
    return 1 if n <= 0
    power = 1
    power *= 2 while power < n
    power
  end
end
