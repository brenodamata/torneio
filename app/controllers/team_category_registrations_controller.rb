class TeamCategoryRegistrationsController < ApplicationController
  before_action :set_category, only: [:create]
  before_action :set_team, only: [:create]
  before_action :set_registration, only: [:destroy]

  def create
    # Check if category is open for registration
    unless @category.registration_open? || @category.draft?
      redirect_to category_path(@category), 
                  alert: "Registration is closed for this category."
      return
    end

    # Check if category is full
    if @category.teams.count >= @category.num_teams
      redirect_to category_path(@category), 
                  alert: "This category is full (#{@category.num_teams} teams maximum)."
      return
    end

    # Check if team already registered
    if @category.teams.include?(@team)
      redirect_to category_path(@category), 
                  alert: "Team is already registered in this category."
      return
    end

    # Check if team has exactly 2 players
    if @team.team_players.count != 2
      redirect_to category_path(@category), 
                  alert: "Team must have exactly 2 players to register."
      return
    end

    registration = TeamCategoryRegistration.new(
      team: @team,
      category: @category,
      status: 'registered',
      registered_at: Time.current
    )

    if registration.save
      redirect_to category_path(@category), 
                  notice: "#{@team.name} successfully registered to #{@category.name}."
    else
      redirect_to category_path(@category), 
                  alert: "Failed to register team: #{registration.errors.full_messages.join(', ')}"
    end
  end

  def destroy
    # Check if category allows unregistration
    if @registration.category.groups_in_progress? || @registration.category.knockout_in_progress? || @registration.category.completed?
      redirect_to category_path(@registration.category), 
                  alert: "Cannot unregister team after tournament has started."
      return
    end

    team_name = @registration.team.name
    category_name = @registration.category.name
    category = @registration.category

    if @registration.destroy
      redirect_to category_path(category), 
                  notice: "#{team_name} successfully unregistered from #{category_name}."
    else
      redirect_to category_path(category), 
                  alert: "Failed to unregister team."
    end
  end

  private

  def set_category
    @category = Category.find(params[:category_id])
  end

  def set_team
    @team = Team.find(params[:team_id])
  end

  def set_registration
    @registration = TeamCategoryRegistration.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    redirect_to root_path, alert: "Registration not found."
  end
end
