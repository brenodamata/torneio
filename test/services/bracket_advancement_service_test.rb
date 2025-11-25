require "test_helper"

class BracketAdvancementServiceTest < ActiveSupport::TestCase
  def setup
    @tournament = tournaments(:one)
    @category = categories(:one)
    @bracket = Bracket.create!(
      category: @category,
      bracket_type: 'single_elim',
      status: 'pending'
    )

    # Create teams
    @team1 = @tournament.teams.create!(name: "Team 1", status: "active")
    @team2 = @tournament.teams.create!(name: "Team 2", status: "active")
    @team3 = @tournament.teams.create!(name: "Team 3", status: "active")
    @team4 = @tournament.teams.create!(name: "Team 4", status: "active")

    # Create a simple bracket: 2 semifinal matches feeding into 1 final
    @semi1 = BracketMatch.create!(
      bracket: @bracket,
      team_1: @team1,
      team_2: @team2,
      round_number: 1,
      match_number: 1,
      status: 'ready'
    )

    @semi2 = BracketMatch.create!(
      bracket: @bracket,
      team_1: @team3,
      team_2: @team4,
      round_number: 1,
      match_number: 2,
      status: 'ready'
    )

    @final = BracketMatch.create!(
      bracket: @bracket,
      round_number: 2,
      match_number: 1,
      status: 'pending'
    )

    # Link semifinals to final
    @semi1.update!(winner_next_match: @final)
    @semi2.update!(winner_next_match: @final)
  end

  test "successfully advances winner to next match" do
    # Complete first semifinal
    @semi1.update!(team_1_score: 21, team_2_score: 15)

    result = BracketAdvancementService.new(@semi1).call

    assert result[:success]
    assert_equal @team1, @semi1.reload.winner
    assert_equal @team2, @semi1.loser
    assert_equal 'completed', @semi1.status
    assert_not_nil @semi1.completed_at

    # Winner should be advanced to final
    assert_equal @team1, @final.reload.team_1
  end

  test "marks next match as ready when both teams arrive" do
    # Complete both semifinals
    @semi1.update!(team_1_score: 21, team_2_score: 15)
    BracketAdvancementService.new(@semi1).call

    @semi2.update!(team_1_score: 18, team_2_score: 21)
    BracketAdvancementService.new(@semi2).call

    # Final should now have both teams and be ready
    @final.reload
    assert_equal @team1, @final.team_1
    assert_equal @team4, @final.team_2
    assert_equal 'ready', @final.status
  end

  test "completes bracket when final match is won" do
    # Complete semifinals
    @semi1.update!(team_1_score: 21, team_2_score: 15)
    BracketAdvancementService.new(@semi1).call

    @semi2.update!(team_1_score: 18, team_2_score: 21)
    BracketAdvancementService.new(@semi2).call

    # Complete final
    @final.reload
    @final.update!(team_1_score: 21, team_2_score: 19)
    result = BracketAdvancementService.new(@final).call

    assert result[:success]
    assert result[:bracket_complete]
    assert_equal @team1, @final.reload.winner
    assert_equal 'completed', @bracket.reload.status
  end

  test "prevents advancement when match is already completed" do
    @semi1.update!(team_1_score: 21, team_2_score: 15, completed_at: Time.current)

    result = BracketAdvancementService.new(@semi1).call

    assert_not result[:success]
    assert_match /already completed/, result[:message]
  end

  test "prevents advancement when scores are missing" do
    @semi1.update!(team_1_score: 21, team_2_score: nil)

    result = BracketAdvancementService.new(@semi1).call

    assert_not result[:success]
    assert_match /required/, result[:message]
  end

  test "prevents advancement when teams are missing" do
    @semi1.update!(team_2: nil, team_1_score: 21, team_2_score: 15)

    result = BracketAdvancementService.new(@semi1).call

    assert_not result[:success]
    assert_match /required/, result[:message]
  end

  test "prevents advancement when scores are tied" do
    @semi1.update!(team_1_score: 21, team_2_score: 21)

    result = BracketAdvancementService.new(@semi1).call

    assert_not result[:success]
    assert_match /required/, result[:message]
  end

  test "correctly determines winner when team 2 wins" do
    @semi1.update!(team_1_score: 15, team_2_score: 21)

    result = BracketAdvancementService.new(@semi1).call

    assert result[:success]
    assert_equal @team2, @semi1.reload.winner
    assert_equal @team1, @semi1.loser
  end

  test "second semifinal winner goes to team_2 of final" do
    # Complete both semifinals
    @semi1.update!(team_1_score: 21, team_2_score: 15)
    BracketAdvancementService.new(@semi1).call

    @semi2.update!(team_1_score: 18, team_2_score: 21)
    BracketAdvancementService.new(@semi2).call

    # Verify positioning
    @final.reload
    assert_equal @team1, @final.team_1 # Winner of first semi
    assert_equal @team4, @final.team_2 # Winner of second semi
  end
end
