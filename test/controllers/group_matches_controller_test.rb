require "test_helper"

class GroupMatchesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @match = group_matches(:one)
    @group = @match.group
  end

  test "should update match score" do
    patch group_match_url(@match), params: { group_match: { team_1_score: 6, team_2_score: 4 } }
    assert_redirected_to root_url # Fallback location
    
    @match.reload
    assert_equal 6, @match.team_1_score
    assert_equal 4, @match.team_2_score
    assert_equal "completed", @match.status
    assert_not_nil @match.winner_id
  end

  test "should update standings on match completion" do
    # Ensure standings are calculated
    patch group_match_url(@match), params: { group_match: { team_1_score: 6, team_2_score: 4 } }
    
    standing = @group.group_standings.find_by(team: @match.team_1)
    assert_equal 1, standing.wins
    assert_equal 3, standing.points
  end
end
