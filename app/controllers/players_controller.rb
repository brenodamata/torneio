class PlayersController < ApplicationController
  before_action :set_tournament
  before_action :set_player, only: [:show, :edit, :update, :destroy]

  def index
    @players = @tournament.players.order(:name)
  end

  def show
    @teams = @player.teams
  end

  def new
    @player = @tournament.players.new
  end

  def create
    @player = @tournament.players.new(player_params)

    if @player.save
      redirect_to [@tournament, @player], notice: "Player was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @player.update(player_params)
      redirect_to [@tournament, @player], notice: "Player was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @player.destroy
    redirect_to tournament_players_url(@tournament), notice: "Player was successfully deleted."
  end

  private

  def set_tournament
    @tournament = Tournament.find(params[:tournament_id])
  end

  def set_player
    @player = @tournament.players.find(params[:id])
  end

  def player_params
    params.require(:player).permit(:name, :email, :phone, :notes)
  end
end
