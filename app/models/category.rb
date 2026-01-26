class Category < ApplicationRecord
  has_many :pomodoros

  validates :name, presence: true, length: { minimum: 2 }

  before_save :normalize_name

  CATEGORIES = {
    school: "School",
    work: "Work"
  }.freeze

  def self.category_options
    CATEGORIES.map { |key, name| [name, name] }
  end

  private

  def normalize_name
    self.name = name.strip.capitalize
  end
end
