require 'rails_helper'

RSpec.describe JobExecution, type: :model do

  let(:client) { Client.create!(name: "nike", concurrency_limit: 2) }
  let(:job) { client.jobs.create!(priority: :high, workload: "task") }

  it "creates a job execution record" do
    execution = JobExecution.create!(
      job: job,
      started_at: Time.current,
      status: "running"
    )

    expect(execution.job).to eq(job)
    expect(execution.status).to eq("running")
  end

  it "updates execution status to completed" do
    execution = JobExecution.create!(
      job: job,
      started_at: Time.current,
      status: "running"
    )

    execution.update!(
      finished_at: Time.current,
      status: "completed"
    )

    expect(execution.status).to eq("completed")
    expect(execution.finished_at).not_to be_nil
  end

  it "belongs to a job" do
    execution = JobExecution.create!(
      job: job,
      started_at: Time.current,
      status: "running"
    )

    expect(execution.job_id).to eq(job.id)
  end

end