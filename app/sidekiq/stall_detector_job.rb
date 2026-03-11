class StallDetectorJob
  include Sidekiq::Job

  def perform
    Job.running.find_each do |job|

      heartbeat = REDIS.get("job_heartbeat:#{job.id}")

      next if heartbeat.present?

      job.with_lock do
        next unless job.running?
        job.stall!
      end

    end
  end
end