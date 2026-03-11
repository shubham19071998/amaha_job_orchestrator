class CreateJobs < ActiveRecord::Migration[8.1]
  def change
    create_table :jobs do |t|
      t.references :client, null: false, foreign_key: true
      t.integer :priority
      t.string :workload
      t.string :state
      t.integer :retry_count
      t.datetime :last_heartbeat_at

      t.timestamps
    end
  end
end
