class GroupMatchesController < ApplicationController
  before_action :set_match, only: [:update]

  def update
    if @match.update(match_params)
      # Check if match is completed
      if @match.team_1_score.present? && @match.team_2_score.present?
        winner_id = determine_winner_id
        @match.update(status: 'completed', completed_at: Time.current, winner_id: winner_id)
        
        # Update standings
        StandingsCalculatorService.new(@match.group).call
        
        # Broadcast standings update via ActionCable
        broadcast_standings_update
      end

      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(@match, partial: "matches/match", locals: { match: @match })
        end
        format.html { redirect_back fallback_location: root_path, notice: "Match updated." }
      end
    else
      respond_to do |format|
        format.html { redirect_back fallback_location: root_path, alert: "Failed to update match." }
      end
    end
  end

  private

  def set_match
    @match = GroupMatch.find(params[:id])
  end

  def determine_winner_id
    if @match.team_1_score > @match.team_2_score
      @match.team_1_id
    elsif @match.team_2_score > @match.team_1_score
      @match.team_2_id
    else
      nil # Draw
    end
  end

  def broadcast_standings_update
    standings = @match.group.group_standings.order(:position)
    html = ApplicationController.render(
      partial: 'groups/standings_table_body',
      locals: { standings: standings }
    )
    
    channel_name = "group_standings:#{@match.group.id}"
    Rails.logger.info "Broadcasting to channel: #{channel_name}"
    Rails.logger.info "HTML length: #{html.length}"
    
    # Broadcast to the group-specific channel
    ActionCable.server.broadcast(
      channel_name,
      { html: html }
    )
    
    Rails.logger.info "Broadcast completed"
  end

  def match_params
    params.require(:group_match).permit(:team_1_score, :team_2_score)
  end
end
