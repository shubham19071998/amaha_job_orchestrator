class HeartbeatService
  def self.start(job)
    return "test" if Rails.env.test? # Return a placeholder in tests

    Thread.new do
      loop do
        REDIS.setex("job_heartbeat:#{job.id}", 60, Time.now.to_i)
        sleep 20
      end
    end
  end

  def self.stop(job)
    REDIS.del("job_heartbeat:#{job.id}")
  end
end
