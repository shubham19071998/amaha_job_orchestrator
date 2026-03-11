require 'rails_helper'

RSpec.describe StallDetectorJob, type: :job do

  let(:client) { Client.create!(name: "nike", concurrency_limit: 2) }
  let(:job) { client.jobs.create!(priority: :high, workload: "task") }

  before do
    job.start!
  end

  it "marks job stalled when heartbeat missing" do

    allow(REDIS).to receive(:get).and_return(nil)

    StallDetectorJob.new.perform

    expect(job.reload.state).to eq("stalled")
  end

end
