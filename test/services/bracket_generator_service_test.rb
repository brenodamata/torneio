require "test_helper"

class BracketGeneratorServiceTest < ActiveSupport::TestCase
  setup do
    @tournament = Tournament.create!(name: "Test Tournament", start_date: Date.today, end_date: Date.today + 1.week)
    @category = Category.create!(name: "Test Category", tournament: @tournament, day_number: 1, num_teams: 16, format_type: "groups_knockout", status: "draft")
    
    # Create 4 teams
    4.times do |i|
      team = Team.create!(name: "Team #{i+1}", tournament: @tournament, status: 'active')
      TeamCategoryRegistration.create!(team: team, category: @category)
    end
  end

  test "generates single elimination bracket for 4 teams" do
    service = BracketGeneratorService.new(@category)
    result = service.call

    assert result[:success]
    bracket = result[:bracket]
    assert_not_nil bracket
    assert_equal 'single_elim', bracket.bracket_type
    
    # 4 teams -> 3 matches (2 semis, 1 final)
    assert_equal 3, bracket.bracket_matches.count
    
    # Check rounds
    assert_equal 2, bracket.bracket_matches.where(round_number: 1).count
    assert_equal 1, bracket.bracket_matches.where(round_number: 2).count
  end

  test "fails if bracket already exists" do
    Bracket.create!(category: @category, bracket_type: 'single_elim', status: 'pending')
    
    service = BracketGeneratorService.new(@category)
    result = service.call

    assert_not result[:success]
    assert_equal "Bracket already exists", result[:message]
  end

  test "fails if not enough teams" do
    @category.teams.destroy_all
    Team.create!(name: "Team 1", tournament: @tournament)
    # Only 1 team (and not registered)
    
    service = BracketGeneratorService.new(@category)
    result = service.call

    assert_not result[:success]
    assert_equal "Not enough teams", result[:message]
  end
end
