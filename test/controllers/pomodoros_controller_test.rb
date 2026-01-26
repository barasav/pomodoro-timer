require "test_helper"

class PomodorosControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get pomodoros_url

    assert_response :success
  end

  test "should create pomodoro with existing category" do
    category = categories(:one)

    assert_difference("Pomodoro.count") do
      post pomodoros_url, params: { pomodoro: { category_name: category.name } }, as: :turbo_stream
    end
    pomodoro = Pomodoro.last

    assert_equal category.id, pomodoro.category_id
    assert_equal category.name, pomodoro.category.name
  end
end
