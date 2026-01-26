class AddJobIdToPomodoros < ActiveRecord::Migration[8.1]
  def change
    add_column :pomodoros, :job_id, :string
  end
end
