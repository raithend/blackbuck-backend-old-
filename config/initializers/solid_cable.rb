if defined?(SolidCable)
  SolidCable.configure do |config|
    config.redis_url = ENV['REDIS_URL'] if ENV['REDIS_URL'].present?
  end
end