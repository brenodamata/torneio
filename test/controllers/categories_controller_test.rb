require "test_helper"

class CategoriesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @tournament = tournaments(:one)
    @category = categories(:one)
  end

  test "should get index" do
    get tournament_categories_url(@tournament)
    assert_response :success
  end

  test "should get new" do
    get new_tournament_category_url(@tournament)
    assert_response :success
  end

  test "should create category" do
    assert_difference("Category.count") do
      post tournament_categories_url(@tournament), params: { category: { name: "New Category", day_number: 1, num_teams: 8, format_type: "groups_knockout" } }
    end

    assert_redirected_to category_url(Category.last)
  end

  test "should show category" do
    get category_url(@category)
    assert_response :success
  end

  test "should get edit" do
    get edit_category_url(@category)
    assert_response :success
  end

  test "should update category" do
    patch category_url(@category), params: { category: { name: "Updated Name" } }
    assert_redirected_to category_url(@category)
  end

  test "should destroy category" do
    assert_difference("Category.count", -1) do
      delete category_url(@category)
    end

    assert_redirected_to tournament_categories_url(@tournament)
  end
end
