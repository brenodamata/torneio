class BracketMatchesController < ApplicationController
  before_action :set_bracket_match, only: [:update]

  def update
    # Prevent editing completed matches
    if @bracket_match.completed_at.present?
      redirect_to bracket_path(@bracket_match.bracket),
                  alert: "Cannot edit a completed match."
      return
    end

    if @bracket_match.update(bracket_match_params)
      # If both scores are present, advance the winner
      if @bracket_match.team_1_score.present? && @bracket_match.team_2_score.present?
        result = BracketAdvancementService.new(@bracket_match).call

        if result[:success]
          # Broadcast update via ActionCable
          BracketChannel.broadcast_to(
            @bracket_match.bracket,
            {
              action: 'match_updated',
              match_id: @bracket_match.id,
              bracket_complete: result[:bracket_complete],
              winner_id: @bracket_match.winner_id
            }
          )

          if result[:bracket_complete]
            redirect_to bracket_path(@bracket_match.bracket),
                        notice: "Match completed! #{@bracket_match.winner.name} wins the tournament!"
          else
            redirect_to bracket_path(@bracket_match.bracket),
                        notice: "Match completed. #{@bracket_match.winner.name} advances to the next round."
          end
        else
          redirect_to bracket_path(@bracket_match.bracket),
                      alert: "Error advancing match: #{result[:message]}"
        end
      else
        # Scores updated but not both present yet
        redirect_to bracket_path(@bracket_match.bracket),
                    notice: "Scores updated."
      end
    else
      redirect_to bracket_path(@bracket_match.bracket),
                  alert: "Failed to update match scores.",
                  status: :unprocessable_entity
    end
  end

  private

  def set_bracket_match
    @bracket_match = BracketMatch.find(params[:id])
  end

  def bracket_match_params
    params.require(:bracket_match).permit(:team_1_score, :team_2_score)
  end
end
