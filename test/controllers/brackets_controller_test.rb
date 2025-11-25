require "test_helper"

class BracketsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @bracket = brackets(:one)
  end

  test "should show bracket" do
    get bracket_url(@bracket)
    assert_response :success
  end

  test "should create bracket" do
    # Create a category with teams but no bracket
    tournament = Tournament.create!(name: "Test Tournament 2", start_date: Date.today, end_date: Date.today + 1.week)
    category = Category.create!(name: "Test Category 2", tournament: tournament, day_number: 1, num_teams: 16, format_type: "groups_knockout", status: "draft")
    
    4.times do |i|
      team = Team.create!(name: "Team #{i+1}", tournament: tournament, status: 'active')
      TeamCategoryRegistration.create!(team: team, category: category)
    end

    assert_difference("Bracket.count") do
      post category_brackets_url(category)
    end

    assert_redirected_to bracket_url(Bracket.last)
    assert_equal "Bracket generated successfully.", flash[:notice]
  end
end
