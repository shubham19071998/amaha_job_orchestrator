# REDIS = Redis.new(url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0"))

# config/initializers/redis.rb
REDIS = Redis.new(
  url: ENV.fetch("REDIS_URL", "redis://127.0.0.1:6379/0"),
  timeout: 5,
  reconnect_attempts: 3
)