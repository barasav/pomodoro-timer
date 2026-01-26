class NotifyPomodoroFinishJob < ApplicationJob
  queue_as :default

  def perform(pomodoro_id)
    pomodoro = Pomodoro.find(pomodoro_id)

    Turbo::StreamsChannel.broadcast_replace_to(
      "pomodoro_updates",
      target: "pomodoro_timer",
      partial: "pomodoros/done",
      locals: { pomodoro: pomodoro }
    )
  end
end
