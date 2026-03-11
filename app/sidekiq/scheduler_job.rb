class SchedulerJob
  include Sidekiq::Job

  sidekiq_options queue: :scheduler

  def perform(_job_id = nil)

    client = FairScheduler.next_client
    return unless client

    client.with_lock do

      running_jobs = client.jobs.running.count
      return if running_jobs >= client.concurrency_limit

      job = FairScheduler.next_job_for_client(client)
      return unless job

      job.with_lock do
        return unless job.queued?
        job.start!
      end

      queue = case job.priority
              when "high" then :executor_high
              when "medium" then :executor_medium
              else :executor_low
              end

      ExecutorJob.set(queue: queue).perform_async(job.id)

      client.touch
    end

  end

end