class ExecutorJob
  include Sidekiq::Job
  sidekiq_options queue: :executor

  def perform(job_id)
    job = Job.find(job_id)

    heartbeat_thread = HeartbeatService.start(job)

    begin
      WorkloadSimulator.run(job.workload)
      job.with_lock { job.complete! }
    rescue => e
      RetryService.retry(job)
    ensure
      HeartbeatService.stop(job)
      heartbeat_thread.kill if heartbeat_thread.is_a?(Thread) # Only kill actual threads
    end
  end
end
