require "test_helper"

class StandingsCalculatorServiceTest < ActiveSupport::TestCase
  setup do
    @tournament = tournaments(:one)
    @category = categories(:one)
    @group = groups(:one)
    
    # Clear existing data
    @group.group_matches.destroy_all
    @group.group_standings.destroy_all
    @group.teams.destroy_all

    # Create teams
    @team1 = Team.create!(name: "Team 1", tournament: @tournament)
    @team2 = Team.create!(name: "Team 2", tournament: @tournament)
    @team3 = Team.create!(name: "Team 3", tournament: @tournament)

    # Add teams to group
    @group.teams << @team1
    @group.teams << @team2
    @group.teams << @team3
  end

  test "calculates standings correctly for a single match" do
    # Team 1 beats Team 2 (6-4)
    GroupMatch.create!(
      group: @group,
      team_1: @team1,
      team_2: @team2,
      team_1_score: 6,
      team_2_score: 4,
      winner: @team1,
      status: "completed"
    )

    StandingsCalculatorService.new(@group).call

    t1_standing = @group.group_standings.find_by(team: @team1)
    t2_standing = @group.group_standings.find_by(team: @team2)
    t3_standing = @group.group_standings.find_by(team: @team3)

    assert_equal 1, t1_standing.matches_played
    assert_equal 1, t1_standing.wins
    assert_equal 0, t1_standing.losses
    assert_equal 3, t1_standing.points
    assert_equal 6, t1_standing.points_for
    assert_equal 4, t1_standing.points_against
    assert_equal 2, t1_standing.points_differential
    assert_equal 1, t1_standing.position

    assert_equal 1, t2_standing.matches_played
    assert_equal 0, t2_standing.wins
    assert_equal 1, t2_standing.losses
    assert_equal 0, t2_standing.points
    assert_equal 4, t2_standing.points_for
    assert_equal 6, t2_standing.points_against
    assert_equal -2, t2_standing.points_differential
    assert_equal 3, t2_standing.position # T3 (0 diff) > T2 (-2 diff)
    
    # Team 3 has 0 played, 0 points. 
    # Logic: Points DESC (0), Wins DESC (0), Diff DESC (0), PF DESC (0).
    # Team 2 has 0 points, 0 wins, -2 diff.
    # So Team 3 (0 diff) > Team 2 (-2 diff).
    assert_equal 2, t3_standing.position
    assert_equal 3, t2_standing.position
  end

  test "calculates standings correctly for multiple matches" do
    # T1 vs T2: 6-4 (T1 wins)
    GroupMatch.create!(group: @group, team_1: @team1, team_2: @team2, team_1_score: 6, team_2_score: 4, winner: @team1, status: "completed")
    
    # T2 vs T3: 6-2 (T2 wins)
    GroupMatch.create!(group: @group, team_1: @team2, team_2: @team3, team_1_score: 6, team_2_score: 2, winner: @team2, status: "completed")

    # T3 vs T1: 6-5 (T3 wins)
    GroupMatch.create!(group: @group, team_1: @team3, team_2: @team1, team_1_score: 6, team_2_score: 5, winner: @team3, status: "completed")

    StandingsCalculatorService.new(@group).call

    # T1: 1W, 1L, 3pts. Diff: +2 -1 = +1. PF: 6+5=11.
    # T2: 1W, 1L, 3pts. Diff: -2 +4 = +2. PF: 4+6=10.
    # T3: 1W, 1L, 3pts. Diff: -4 +1 = -3. PF: 2+6=8.

    # Ranking:
    # 1. T2 (3pts, 1W, +2 diff)
    # 2. T1 (3pts, 1W, +1 diff)
    # 3. T3 (3pts, 1W, -3 diff)

    t1 = @group.group_standings.find_by(team: @team1)
    t2 = @group.group_standings.find_by(team: @team2)
    t3 = @group.group_standings.find_by(team: @team3)

    assert_equal 2, t1.position
    assert_equal 1, t2.position
    assert_equal 3, t3.position
  end
end
