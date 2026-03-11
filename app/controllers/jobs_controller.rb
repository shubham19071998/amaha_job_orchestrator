class JobsController < ApplicationController
  rescue_from ActiveRecord::RecordNotFound, with: :client_not_found

  def create
    job_params = params.require(:job).permit(:client_id, :priority, :workload)

    unless Job.priorities.keys.include?(job_params[:priority])
      return render json: {
        error: "'#{job_params[:priority]}' is not a valid priority",
        valid_priorities: Job.priorities.keys
      }, status: :unprocessable_entity
    end

    client = Client.find(job_params[:client_id])

    job = client.jobs.create!(
      priority: job_params[:priority],
      workload: job_params[:workload],
      state: "queued",
      retry_count: 0
    )

    # Send to scheduler for orchestration
    SchedulerJob.perform_async

    render json: {
      job_id: job.id,
      status: job.state
    }, status: :accepted
  end

  private

  def client_not_found
    render json: {
      error: "Client not found",
      message: "The provided client_id does not exist"
    }, status: :not_found
  end

end