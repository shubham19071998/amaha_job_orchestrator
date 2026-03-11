class FairScheduler

  def self.next_job_for_client(client)

    client.jobs
          .queued
          .order(priority: :desc, created_at: :asc)
          .first

  end

  def self.next_client

    Client.joins(:jobs)
          .where(jobs: { state: "queued" })
          .distinct
          .order("clients.updated_at ASC")
          .first

  end

end