require "test_helper"

class GroupsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @category = categories(:one)
    @group = groups(:one)
  end

  test "should get index" do
    get category_groups_url(@category)
    assert_response :success
  end

  test "should get show" do
    get group_url(@group)
    assert_response :success
  end

  test "should generate groups" do
    # Setup fresh data for generation test
    tournament = Tournament.create!(name: "Gen Tournament", start_date: Date.today, end_date: Date.today + 1.week)
    category = Category.create!(name: "Gen Category", tournament: tournament, day_number: 1, num_teams: 4, format_type: "groups_knockout", status: "draft", num_groups: 1)
    
    4.times do |i|
      team = Team.create!(name: "Team #{i+1}", tournament: tournament, status: 'active')
      TeamCategoryRegistration.create!(team: team, category: category)
    end

    assert_difference("Group.count", 1) do
      post generate_category_groups_url(category)
    end

    assert_redirected_to category_groups_url(category)
    assert_equal "Groups generated successfully.", flash[:notice]
  end


end
