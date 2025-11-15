class TeamsController < ApplicationController
  before_action :set_tournament
  before_action :set_team, only: [:show, :edit, :update, :destroy]

  def index
    @teams = @tournament.teams.includes(:players, :categories)
  end

  def show
    @team_players = @team.team_players.includes(:player)
    @categories = @team.categories
  end

  def new
    @team = @tournament.teams.new
    @players = @tournament.players.order(:name)
  end

  def create
    @team = @tournament.teams.new(team_params)

    if @team.save
      redirect_to [@tournament, @team], notice: "Team was successfully created."
    else
      @players = @tournament.players.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @players = @tournament.players.order(:name)
  end

  def update
    if @team.update(team_params)
      redirect_to [@tournament, @team], notice: "Team was successfully updated."
    else
      @players = @tournament.players.order(:name)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @team.destroy
    redirect_to tournament_teams_url(@tournament), notice: "Team was successfully deleted."
  end

  private

  def set_tournament
    @tournament = Tournament.find(params[:tournament_id])
  end

  def set_team
    @team = @tournament.teams.find(params[:id])
  end

  def team_params
    params.require(:team).permit(:name, :status)
  end
end
