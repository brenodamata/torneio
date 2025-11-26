class PlayersController < ApplicationController
  before_action :set_player, only: [:show, :edit, :update, :destroy]

  def index
    @players = Player.order(:name)
  end

  def show
    @teams = @player.teams.includes(:tournament)
  end

  def new
    @player = Player.new
  end

  def create
    @player = Player.new(player_params)

    if @player.save
      # If creating from team page, add player to team and redirect back
      if params[:redirect_to_team].present? && params[:team_id].present? && params[:tournament_id].present?
        tournament = Tournament.find(params[:tournament_id])
        team = tournament.teams.find(params[:team_id])
        
        # Create team_player association
        TeamPlayer.create!(team: team, player: @player)
        
        redirect_to params[:redirect_to_team], notice: "#{@player.name} was created and added to the team."
      else
        respond_to do |format|
          format.html { redirect_to @player, notice: "Player was successfully created." }
          format.json { render json: { id: @player.id, name: @player.name, email: @player.email }, status: :created }
        end
      end
    else
      respond_to do |format|
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @player.errors, status: :unprocessable_entity }
      end
    end
  end

  def edit
  end

  def update
    if @player.update(player_params)
      redirect_to @player, notice: "Player was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @player.destroy
    redirect_to players_url, notice: "Player was successfully deleted."
  end

  private

  def set_player
    @player = Player.find(params[:id])
  end

  def player_params
    params.require(:player).permit(:name, :email, :phone, :notes)
  end
end
