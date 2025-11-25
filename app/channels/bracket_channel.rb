class BracketChannel < ApplicationCable::Channel
  def subscribed
    bracket = Bracket.find(params[:bracket_id])
    stream_for bracket
  end

  def unsubscribed
    # Any cleanup needed when channel is unsubscribed
  end
end
