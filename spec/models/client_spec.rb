require 'rails_helper'

RSpec.describe Client, type: :model do

  it "creates a client with concurrency limit" do
    client = Client.create!(name: "nike", concurrency_limit: 3)

    expect(client.concurrency_limit).to eq(3)
  end

  it "can have many jobs" do
    client = Client.create!(name: "nike", concurrency_limit: 3)

    job = client.jobs.create!(priority: :high, workload: "task")

    expect(client.jobs).to include(job)
  end

end