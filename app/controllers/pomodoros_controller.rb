class PomodorosController < ApplicationController
  POMODORO_DURATION = 25.minutes

  def index
    if pomodoro_finished?
      clear_pomodoro_session
    end

    setup_view_variables
  end

  def create
    if current_pomodoro
      if current_pomodoro.remaining_seconds > 0
        return redirect_to root_path, alert: "Pomodoro already running!"
      else
        clear_pomodoro_session
      end
    end

    @pomodoro = Pomodoro.new(
      started_at: Time.current,
      finished_at: POMODORO_DURATION.from_now
    )

    @pomodoro.category = Category.find_or_create_by!(name: pomodoro_params[:category_name]) if pomodoro_params[:category_name].present?

    if @pomodoro.save
      session[:pomodoro_id] = @pomodoro.id
      @pomodoro.schedule_notification_job

      respond_with_notice("Pomodoro started!")
    else
      redirect_to root_path, alert: "Failed to start pomodoro."
    end
  end

  def complete
    session[:completed_pomodoros] = (session[:completed_pomodoros] || 0) + 1
    clear_pomodoro_session

    redirect_to root_path, notice: "Completed pomodoro!"
  end

  def reset
    current_pomodoro&.cancel_notification_job

    clear_pomodoro_session
    setup_view_variables

    respond_with_notice("Pomodoro reset!")
  end

  def pause
    return unless current_pomodoro
    return redirect_to root_path, alert: "Pomodoro is already paused!" if pomodoro_paused?

    @pomodoro = current_pomodoro
    @remaining_seconds = params[:remaining_seconds]&.to_i || @pomodoro.remaining_seconds
    session[:pomodoro_paused] = true
    session[:pomodoro_paused_remaining_seconds] = @remaining_seconds
    session[:pomodoro_paused_at] = Time.current

    @pomodoro.cancel_notification_job

    respond_with_notice
  end

  def resume
    return unless current_pomodoro
    return redirect_to root_path, alert: "Pomodoro is not paused!" unless pomodoro_paused?

    @pomodoro = current_pomodoro
    if session[:pomodoro_paused_remaining_seconds]
      new_finished_at = Time.current + session[:pomodoro_paused_remaining_seconds].seconds
      @pomodoro.update(finished_at: new_finished_at)
      @pomodoro.schedule_notification_job

      session[:pomodoro_paused_remaining_seconds] = nil
    end
    session[:pomodoro_paused] = false
    session[:pomodoro_paused_at] = nil
    @remaining_seconds = @pomodoro.remaining_seconds

    respond_with_notice
  end

  private

  def pomodoro_params
    params.require(:pomodoro).permit(:category_name)
  end

  def current_pomodoro
    @current_pomodoro ||= Pomodoro.find_by(id: session[:pomodoro_id]) if session[:pomodoro_id]
  end

  def pomodoro_finished?
    current_pomodoro&.remaining_seconds.to_i <= 0
  end

  def pomodoro_paused?
    session[:pomodoro_paused] == true
  end

  def setup_view_variables
    @pomodoro = current_pomodoro || Pomodoro.new
    @is_paused = pomodoro_paused?
    @category_options = Category.category_options
    @remaining_seconds = @is_paused && session[:pomodoro_paused_remaining_seconds] ?
                         session[:pomodoro_paused_remaining_seconds] :
                         @pomodoro.remaining_seconds
  end

  def clear_pomodoro_session
    session[:pomodoro_id] = nil
    session[:pomodoro_paused] = nil
    session[:pomodoro_paused_remaining_seconds] = nil
    session[:pomodoro_paused_at] = nil
  end

  def respond_with_notice(notice = nil)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to root_path, (notice ? { notice: notice } : {}) }
    end
  end
end
