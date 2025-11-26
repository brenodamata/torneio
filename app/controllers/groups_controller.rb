class GroupsController < ApplicationController
  before_action :set_category, only: [:index, :generate, :destroy_all]
  before_action :set_group, only: [:show]

  def index
    @groups = @category.groups.includes(:group_standings, :teams)
  end

  def show
    @standings = @group.group_standings.order(:position)
    @matches = @group.group_matches.includes(:team_1, :team_2).order(:scheduled_at)
  end

  def generate
    result = GroupGeneratorService.new(@category).call

    if result[:success]
      redirect_to category_groups_path(@category), notice: "Groups generated successfully."
    else
      redirect_to category_groups_path(@category), alert: "Failed to generate groups: #{result[:message]}"
    end
  end

  def destroy_all
    if @category.groups.any?
      @category.groups.destroy_all
      redirect_to category_groups_path(@category), notice: "All groups deleted successfully."
    else
      redirect_to category_groups_path(@category), alert: "No groups to delete."
    end
  end

  private

  def set_category
    @category = Category.find(params[:category_id])
  end

  def set_group
    @group = Group.find(params[:id])
  end
end
