require 'rails_helper'

RSpec.describe RetryService do

  let(:client) { Client.create!(name: "nike", concurrency_limit: 2) }
  let(:job) { client.jobs.create!(priority: :high, workload: "task") }

  before do
    job.start!
  end

  it "increments retry count" do

    allow(SchedulerJob).to receive(:perform_in)

    RetryService.retry(job)

    expect(job.reload.retry_count).to eq(1)
    expect(SchedulerJob).to have_received(:perform_in)
  end

  it "does not retry when max retries reached" do
    job.update!(retry_count: 5)

    RetryService.retry(job)

    expect(job.reload.retry_count).to eq(5)
    end

end
