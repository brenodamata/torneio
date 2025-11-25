class GroupStandingsChannel < ApplicationCable::Channel
  def subscribed
    group = Group.find(params[:group_id])
    channel_name = "group_standings:#{group.id}"
    Rails.logger.info "Client subscribed to channel: #{channel_name}"
    stream_from channel_name
  end

  def unsubscribed
    Rails.logger.info "Client unsubscribed from GroupStandingsChannel"
    # Any cleanup needed when channel is unsubscribed
  end
end
