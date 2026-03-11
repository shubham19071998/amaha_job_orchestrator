class CreateJobExecutions < ActiveRecord::Migration[8.1]
  def change
    create_table :job_executions do |t|
      t.references :job, null: false, foreign_key: true
      t.datetime :started_at
      t.datetime :finished_at
      t.string :status

      t.timestamps
    end
  end
end
