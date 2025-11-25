require "test_helper"

class GroupGeneratorServiceTest < ActiveSupport::TestCase
  setup do
    @tournament = Tournament.create!(name: "Test Tournament", start_date: Date.today, end_date: Date.today + 1.week)
    @category = Category.create!(name: "Test Category", tournament: @tournament, day_number: 1, num_teams: 16, format_type: "groups_knockout", status: "draft", num_groups: 4)
    
    # Create 16 teams
    16.times do |i|
      team = Team.create!(name: "Team #{i+1}", tournament: @tournament, status: 'active')
      TeamCategoryRegistration.create!(team: team, category: @category)
    end
  end

  test "generates 4 groups for 16 teams" do
    service = GroupGeneratorService.new(@category)
    result = service.call

    assert result[:success]
    assert_equal 4, @category.groups.count
    assert_equal 16, GroupTeam.where(group: @category.groups).count
    assert_equal 16, GroupStanding.where(group: @category.groups).count
    
    # Check distribution (4 teams per group)
    @category.groups.each do |group|
      assert_equal 4, group.teams.count
      # 4 teams -> 3 rounds * 2 matches/round = 6 matches
      assert_equal 6, group.group_matches.count
    end
  end

  test "generates groups for odd number of teams" do
    # Add one more team
    team = Team.create!(name: "Team 17", tournament: @tournament, status: 'active')
    TeamCategoryRegistration.create!(team: team, category: @category)
    
    # 17 teams, 4 groups -> 3 groups of 4, 1 group of 5
    service = GroupGeneratorService.new(@category)
    result = service.call

    assert result[:success]
    assert_equal 4, @category.groups.count
    assert_equal 17, GroupTeam.where(group: @category.groups).count
    
    group_sizes = @category.groups.map { |g| g.teams.count }.sort
    assert_equal [4, 4, 4, 5], group_sizes
    
    # Group with 5 teams should have matches
    # 5 teams -> 5 rounds * 2 matches/round = 10 matches
    group_5 = @category.groups.find { |g| g.teams.count == 5 }
    assert_equal 10, group_5.group_matches.count
  end

  test "fails if groups already exist" do
    Group.create!(category: @category, name: "Group A", position: 1)
    
    service = GroupGeneratorService.new(@category)
    result = service.call

    assert_not result[:success]
    assert_equal "Groups already exist", result[:message]
  end

  test "fails if not enough teams" do
    @category.teams.destroy_all
    Team.create!(name: "Team 1", tournament: @tournament)
    
    service = GroupGeneratorService.new(@category)
    result = service.call

    assert_not result[:success]
    assert_equal "Not enough teams", result[:message]
  end
end
