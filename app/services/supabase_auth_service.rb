class SupabaseAuthService
  def initialize
    @supabase_url = ENV['SUPABASE_AUTH_DB_URL']
    @supabase_key = ENV['SUPABASE_AUTH_DB_ANON_KEY']
  end

  def verify_user(jwt_token)
    response = HTTParty.get(
      "#{@supabase_url}/auth/v1/user",
      headers: {
        'apikey' => @supabase_key,
        'Authorization' => "Bearer #{jwt_token}"
      }
    )

    response.code == 200
  rescue StandardError => e
    Rails.logger.error("Supabase verification error: #{e.message}")
    false
  end

  def get_user_id(jwt_token)
    response = HTTParty.get(
      "#{@supabase_url}/auth/v1/user",
      headers: {
        'apikey' => @supabase_key,
        'Authorization' => "Bearer #{jwt_token}"
      }
    )

    if response.code == 200
      JSON.parse(response.body)['id']
    else
      nil
    end
  rescue StandardError => e
    Rails.logger.error("Supabase user ID fetch error: #{e.message}")
    nil
  end
end 