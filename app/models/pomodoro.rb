class Pomodoro < ApplicationRecord
  belongs_to :category, optional: true

  scope :running, -> { where("finished_at > ?", Time.current) }

  def remaining_seconds
    if persisted?
      return 0 if finished_at.blank?
      [finished_at - Time.current, 0].max.to_i
    else
      1500
    end
  end

  def cancel_notification_job
    return unless job_id.present?

    begin
      job = SolidQueue::Job.find_by(active_job_id: job_id)
      if job && job.finished_at.nil?
        job.update(finished_at: Time.current)
      end
    rescue => e
      Rails.logger.error("Failed to cancel job #{job_id}: #{e.message}")
    end
  end

  def schedule_notification_job
    return unless finished_at.present?

    job = NotifyPomodoroFinishJob.set(wait_until: finished_at).perform_later(id)
    update(job_id: job.job_id)
  end
end
