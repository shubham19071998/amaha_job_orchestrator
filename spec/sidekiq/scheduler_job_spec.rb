require 'rails_helper'

RSpec.describe SchedulerJob, type: :job do

  let!(:client) { Client.create!(name: "nike", concurrency_limit: 1) }
  let!(:job) do
    client.jobs.create!(
      priority: :high,
      workload: "task",
      state: "queued",
      retry_count: 0
    )
  end

  it "moves job to running when quota available" do
    allow(ExecutorJob).to receive_message_chain(:set, :perform_async)

    SchedulerJob.new.perform

    expect(job.reload.state).to eq("running")
  end

  it "does not start job if quota exceeded" do
    client.jobs.create!(
      priority: :high,
      workload: "task2",
      state: "running",
      retry_count: 0
    )

    SchedulerJob.new.perform

    expect(job.reload.state).to eq("queued")
  end

  it "does nothing when there are no queued jobs" do
    Job.delete_all

    expect { SchedulerJob.new.perform }.not_to raise_error
  end

  it "schedules executor job when starting a job" do
    expect(ExecutorJob).to receive_message_chain(:set, :perform_async)

    SchedulerJob.new.perform
  end

end
