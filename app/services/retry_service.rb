class RetryService
  MAX_RETRY = 5

  def self.retry(job)

    job.update!(retry_count: 0) if job.retry_count.nil?

    if job.retry_count >= MAX_RETRY
      job.with_lock { job.fail! if job.running? }
      return
    end

    job.increment!(:retry_count)

    delay = 2 ** job.retry_count

    job.with_lock do
      job.update!(state: "queued")
    end

    SchedulerJob.perform_in(delay.seconds, job.id)

  end
end