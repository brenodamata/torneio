require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  def setup
    @tournament = tournaments(:one)
    @category = categories(:one)
  end

  # State helper methods tests
  test "should correctly identify draft status" do
    @category.update(status: "draft")
    assert @category.draft?
    assert_not @category.registration_open?
  end

  test "should correctly identify all status states" do
    Category::STATUSES.each do |status|
      @category.update(status: status)
      method_name = "#{status}?"
      assert @category.send(method_name), "#{method_name} should return true for status #{status}"
    end
  end

  # Phase name tests
  test "phase_name returns human-readable names" do
    assert_equal "Draft", @category.update(status: "draft") && @category.phase_name
    assert_equal "Registration Open", @category.update(status: "registration_open") && @category.phase_name
    assert_equal "Group Stage", @category.update(status: "groups_in_progress") && @category.phase_name
    assert_equal "Knockout Stage", @category.update(status: "knockout_in_progress") && @category.phase_name
    assert_equal "Completed", @category.update(status: "completed") && @category.phase_name
  end

  # Next phase logic tests
  test "next_phase returns correct progression" do
    @category.update(status: "draft")
    assert_equal "registration_open", @category.next_phase

    @category.update(status: "registration_open")
    assert_equal "registration_closed", @category.next_phase

    @category.update(status: "registration_closed")
    assert_equal "groups_in_progress", @category.next_phase
  end

  test "next_phase skips repechage for non-groups_knockout formats" do
    @category.update(status: "groups_complete", format_type: "double_elim")
    assert_equal "knockout_in_progress", @category.next_phase
  end

  test "next_phase includes repechage for groups_knockout format" do
    @category.update(status: "groups_complete", format_type: "groups_knockout")
    assert_equal "repechage_in_progress", @category.next_phase
  end

  test "next_phase returns nil when completed" do
    @category.update(status: "completed")
    assert_nil @category.next_phase
  end

  # Format detection tests
  test "needs_repechage? returns true for groups_knockout" do
    @category.update(format_type: "groups_knockout")
    assert @category.needs_repechage?
  end

  test "needs_repechage? returns false for other formats" do
    @category.update(format_type: "double_elim")
    assert_not @category.needs_repechage?

    @category.update(format_type: "mixed_split_AB")
    assert_not @category.needs_repechage?
  end

  test "has_groups? returns true for format types with groups" do
    @category.update(format_type: "groups_knockout")
    assert @category.has_groups?

    @category.update(format_type: "mixed_split_AB")
    assert @category.has_groups?
  end

  test "has_groups? returns false for double_elim" do
    @category.update(format_type: "double_elim")
    assert_not @category.has_groups?
  end

  # Advancement guard tests
  test "can_advance? returns true for early phases" do
    @category.update(status: "draft")
    assert @category.can_advance?

    @category.update(status: "registration_open")
    assert @category.can_advance?
  end

  test "can_advance? requires at least 2 teams after registration_closed" do
    @category.update(status: "registration_closed")
    @category.teams.clear
    assert_not @category.can_advance?

    # Add teams through registrations
    team1 = @category.tournament.teams.create!(name: "Team 1", status: "active")
    team2 = @category.tournament.teams.create!(name: "Team 2", status: "active")
    @category.team_category_registrations.create!(team: team1)
    @category.team_category_registrations.create!(team: team2)

    assert @category.can_advance?
  end

  test "can_advance? returns false when completed" do
    @category.update(status: "completed")
    assert_not @category.can_advance?
  end

  # Advance phase tests
  test "advance_phase! successfully advances when allowed" do
    @category.update(status: "draft")
    assert @category.advance_phase!
    assert_equal "registration_open", @category.status
  end

  test "advance_phase! returns false when not allowed" do
    @category.update(status: "completed")
    assert_not @category.advance_phase!
    assert_equal "completed", @category.status
  end

  test "advance_phase! skips repechage for non-groups_knockout formats" do
    @category.update(status: "groups_complete", format_type: "double_elim")
    assert @category.advance_phase!
    assert_equal "knockout_in_progress", @category.status
  end

  # Next action message tests
  test "next_action_message provides helpful guidance" do
    @category.update(status: "draft")
    assert_match /registration/i, @category.next_action_message

    @category.update(status: "groups_in_progress")
    assert_match /group matches/i, @category.next_action_message

    @category.update(status: "completed")
    assert_match /complete/i, @category.next_action_message
  end

  # Progress tracking tests
  test "count methods return zero when no matches exist" do
    @category.groups.destroy_all
    @category.brackets.destroy_all
    @category.repechage_matches.destroy_all

    assert_equal 0, @category.total_group_matches_count
    assert_equal 0, @category.completed_group_matches_count
    assert_equal 0, @category.total_bracket_matches_count
    assert_equal 0, @category.completed_bracket_matches_count
    assert_equal 0, @category.total_repechage_matches_count
    assert_equal 0, @category.completed_repechage_matches_count
  end
end
