class AddIndexesToJobs < ActiveRecord::Migration[7.0]
  def change
    add_index :jobs, [:client_id, :state]
    add_index :jobs, :state
    add_index :jobs, :priority
  end
end