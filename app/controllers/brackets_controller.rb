class BracketsController < ApplicationController
  def show
    @bracket = Bracket.find(params[:id])
    @matches = @bracket.bracket_matches.includes(:team_1, :team_2, :winner).order(:round_number, :match_number)
  end

  def create
    @category = Category.find(params[:category_id])
    result = BracketGeneratorService.new(@category).call

    if result[:success]
      redirect_to bracket_path(result[:bracket]), notice: "Bracket generated successfully."
    else
      redirect_to category_path(@category), alert: "Failed to generate bracket: #{result[:message]}"
    end
  end
end
