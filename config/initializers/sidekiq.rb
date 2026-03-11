require "sidekiq"
require "sidekiq-cron"

Sidekiq.configure_server do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }
end

Sidekiq.configure_client do |config|
  config.redis = { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }
end


Sidekiq.configure_server do |config|

  schedule = {
    "stall_detector" => {
      "class" => "StallDetectorJob",
      "cron" => "*/1 * * * *"
    }
  }

  Sidekiq::Cron::Job.load_from_hash(schedule)

end