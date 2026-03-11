require 'rails_helper'

RSpec.describe Job, type: :model do

  let(:client) { Client.create!(name: "nike", concurrency_limit: 2) }

  it "creates job in queued state by default" do
    job = client.jobs.create!(priority: :high, workload: "task")

    expect(job.state).to eq("queued")
  end

  it "transitions from queued to running" do
    job = client.jobs.create!(priority: :high, workload: "task")

    job.start!

    expect(job.state).to eq("running")
  end

  it "transitions from running to completed" do
    job = client.jobs.create!(priority: :high, workload: "task")

    job.start!
    job.complete!

    expect(job.state).to eq("completed")
  end

  it "transitions from running to failed" do
    job = client.jobs.create!(priority: :high, workload: "task")

    job.start!
    job.fail!

    expect(job.state).to eq("failed")
  end

  it "transitions from running to stalled" do
    job = client.jobs.create!(priority: :high, workload: "task")

    job.start!
    job.stall!

    expect(job.state).to eq("stalled")
  end

  it "does not allow invalid transitions" do
    job = client.jobs.create!(priority: :high, workload: "task")

    expect { job.complete! }.to raise_error(AASM::InvalidTransition)
  end

end
