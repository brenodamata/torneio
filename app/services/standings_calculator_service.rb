class StandingsCalculatorService
  def initialize(group)
    @group = group
  end

  def call
    # Initialize standings hash for all teams in the group
    standings_data = initialize_standings_data

    # Process all completed matches
    @group.group_matches.where(status: 'completed').find_each do |match|
      process_match(match, standings_data)
    end

    # Update or create GroupStanding records
    update_standings_records(standings_data)

    # Calculate positions based on sorting criteria
    update_positions
  end

  private

  def initialize_standings_data
    data = {}
    @group.teams.each do |team|
      data[team.id] = {
        matches_played: 0,
        wins: 0,
        losses: 0,
        points: 0,
        points_for: 0,
        points_against: 0,
        points_differential: 0
      }
    end
    data
  end

  def process_match(match, data)
    team1_id = match.team_1_id
    team2_id = match.team_2_id

    return unless data[team1_id] && data[team2_id]

    # Update matches played
    data[team1_id][:matches_played] += 1
    data[team2_id][:matches_played] += 1

    # Update points for/against
    data[team1_id][:points_for] += match.team_1_score
    data[team1_id][:points_against] += match.team_2_score
    data[team1_id][:points_differential] += (match.team_1_score - match.team_2_score)

    data[team2_id][:points_for] += match.team_2_score
    data[team2_id][:points_against] += match.team_1_score
    data[team2_id][:points_differential] += (match.team_2_score - match.team_1_score)

    # Update wins/losses/points
    if match.winner_id == team1_id
      data[team1_id][:wins] += 1
      data[team1_id][:points] += 3 # 3 points for win
      data[team2_id][:losses] += 1
    elsif match.winner_id == team2_id
      data[team2_id][:wins] += 1
      data[team2_id][:points] += 3 # 3 points for win
      data[team1_id][:losses] += 1
    end
  end

  def update_standings_records(data)
    data.each do |team_id, stats|
      standing = @group.group_standings.find_or_initialize_by(team_id: team_id)
      standing.update!(stats)
    end
  end

  def update_positions
    # Sort by Points DESC, Wins DESC, Differential DESC, Points For DESC
    standings = @group.group_standings.to_a.sort do |a, b|
      compare_standings(a, b)
    end

    # Update position
    standings.each_with_index do |standing, index|
      standing.update_column(:position, index + 1)
    end
  end

  def compare_standings(a, b)
    # Primary: Points (Higher is better)
    cmp = b.points <=> a.points
    return cmp unless cmp.zero?

    # Secondary: Wins (Higher is better)
    cmp = b.wins <=> a.wins
    return cmp unless cmp.zero?

    # Tertiary: Points Differential (Higher is better)
    cmp = b.points_differential <=> a.points_differential
    return cmp unless cmp.zero?

    # Quaternary: Points For (Higher is better)
    b.points_for <=> a.points_for
  end
end
