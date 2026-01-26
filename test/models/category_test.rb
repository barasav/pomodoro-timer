require "test_helper"

class CategoryTest < ActiveSupport::TestCase
  test "validates presence of name" do
    category = Category.new

    assert_not category.valid?
    assert_includes category.errors[:name], "can't be blank"
  end

  test "validates minimum length of name" do
    category = Category.new(name: "A")

    assert_not category.valid?
    assert_includes category.errors[:name], "is too short (minimum is 2 characters)"
  end

  test "normalizes name by stripping and capitalizing" do
    category = Category.new(name: "  work  ")
    category.save!

    assert_equal "Work", category.name
  end

  test "has many pomodoros" do
    category = categories(:one)
    pomodoro = Pomodoro.create!(started_at: Time.current, finished_at: 25.minutes.from_now, category: category)

    assert_includes category.pomodoros, pomodoro
  end

  test "category_options returns array of category names" do
    options = Category.category_options

    assert_kind_of Array, options
    assert options.any? { |option| option.include?("School") || option.include?("Work") }
  end
end
