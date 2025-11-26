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
    @players = Player.order(:name)
  end

  def create
    @team = @tournament.teams.new(team_params)

    if @team.save
      # Add players with positions if provided
      if params[:left_player_id].present? && params[:right_player_id].present?
        @team.team_players.create!(player_id: params[:left_player_id], position: 'left')
        @team.team_players.create!(player_id: params[:right_player_id], position: 'right')
      end
      
      redirect_to [@tournament, @team], notice: "Team was successfully created."
    else
      @players = Player.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @players = Player.order(:name)
  end

  def update
    if @team.update(team_params)
      redirect_to [@tournament, @team], notice: "Team was successfully updated."
    else
      @players = Player.order(:name)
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
