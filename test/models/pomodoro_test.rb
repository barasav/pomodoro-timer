require "test_helper"

class PomodoroTest < ActiveSupport::TestCase
  test "remaining_seconds returns 1500 for new pomodoro" do
    pomodoro = Pomodoro.new
    assert_equal 1500, pomodoro.remaining_seconds
  end

  test "remaining_seconds returns 0 when finished_at is blank" do
    pomodoro = Pomodoro.create!(started_at: 1.hour.ago)
    assert_equal 0, pomodoro.remaining_seconds
  end

  test "remaining_seconds calculates remaining time correctly" do
    finished_at = 5.minutes.from_now
    pomodoro = Pomodoro.create!(started_at: Time.current, finished_at: finished_at)
    remaining = pomodoro.remaining_seconds

    assert remaining > 0
    assert remaining <= 300 # 5 minutes
  end

  test "remaining_seconds returns 0 when finished_at is in the past" do
    pomodoro = Pomodoro.create!(started_at: 1.hour.ago, finished_at: 30.minutes.ago)

    assert_equal 0, pomodoro.remaining_seconds
  end

  test "running scope returns pomodoros with finished_at in the future" do
    running = Pomodoro.create!(started_at: Time.current, finished_at: 25.minutes.from_now)
    finished = Pomodoro.create!(started_at: 1.hour.ago, finished_at: 30.minutes.ago)

    running_pomodoros = Pomodoro.running
    assert_includes running_pomodoros, running
    assert_not_includes running_pomodoros, finished
  end

  test "belongs to category optionally" do
    category = categories(:one)
    pomodoro_with_category = Pomodoro.create!(started_at: Time.current, finished_at: 25.minutes.from_now, category: category)
    pomodoro_without_category = Pomodoro.create!(started_at: Time.current, finished_at: 25.minutes.from_now)

    assert_equal category, pomodoro_with_category.category
    assert_nil pomodoro_without_category.category
  end
end
