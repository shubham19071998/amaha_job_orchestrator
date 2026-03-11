require 'rails_helper'

RSpec.describe ExecutorJob, type: :job do

  let(:client) { Client.create!(name: "nike", concurrency_limit: 2) }
  let(:job) { client.jobs.create!(priority: :high, workload: "task") }

  before do
    job.start!
  end

  it "completes the job after execution" do

    allow(WorkloadSimulator).to receive(:run)

    ExecutorJob.new.perform(job.id)

    expect(WorkloadSimulator).to have_received(:run)

    expect(job.reload.state).to eq("completed")
  end

  it "requeues job when workload crashes" do
    allow(WorkloadSimulator).to receive(:run).and_raise(StandardError)

    ExecutorJob.new.perform(job.id)

    expect(job.reload.state).to eq("queued")
  end
end