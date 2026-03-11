class HealthController < ApplicationController
  def detailed
    redis_status = begin
                     REDIS.ping == "PONG"
                   rescue StandardError
                     false
                   end

    db_status = begin
                  ActiveRecord::Base.connection.execute("SELECT 1")
                  true
                rescue StandardError
                  false
                end

    latency = begin
                Sidekiq::Queue.new.latency.to_f
              rescue StandardError
                Float::INFINITY
              end

    healthy = redis_status && db_status && latency < 15

    render json: {
      database: db_status ? "ok" : "down",
      redis: redis_status ? "ok" : "down",
      sidekiq_latency: latency
    }, status: healthy ? 200 : 503
  end
end
