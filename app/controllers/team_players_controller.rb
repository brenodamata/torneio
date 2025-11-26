class TeamPlayersController < ApplicationController
  before_action :set_tournament_and_team

  def create
    @player = Player.find(params[:player_id])
    @team_player = @team.team_players.build(
      player: @player,
      position: params[:position] || 'left' # Default to 'left' if not specified
    )

    if @team_player.save
      redirect_to tournament_team_path(@tournament, @team), 
                  notice: "#{@player.name} was successfully added to the team as #{params[:position]} player."
    else
      redirect_to tournament_team_path(@tournament, @team), 
                  alert: "Failed to add player to team: #{@team_player.errors.full_messages.join(', ')}"
    end
  end

  def destroy
    @team_player = @team.team_players.find(params[:id])
    player_name = @team_player.player.name
    
    @team_player.destroy
    redirect_to tournament_team_path(@tournament, @team), 
                notice: "#{player_name} was removed from the team."
  end

  private

  def set_tournament_and_team
    @tournament = Tournament.find(params[:tournament_id])
    @team = @tournament.teams.find(params[:team_id])
  end
end
