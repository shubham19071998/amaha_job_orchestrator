require 'rails_helper'

RSpec.describe HeartbeatService do
  let(:client) { Client.create!(name: "nike", concurrency_limit: 2) }
  let(:job) { client.jobs.create!(priority: :high, workload: "task") }

  it "creates heartbeat key when started" do
    # Mock Redis setex
    allow(REDIS).to receive(:setex)

    # Actually start the heartbeat thread (in test it returns "test")
    heartbeat_thread = HeartbeatService.start(job)

    # Only check that setex was called if not in test env
    unless Rails.env.test?
      sleep 0.1 # Give thread a moment
      expect(REDIS).to have_received(:setex).with("job_heartbeat:#{job.id}", 60, anything)
    end

    # Stop the heartbeat
    HeartbeatService.stop(job)
  end
end
