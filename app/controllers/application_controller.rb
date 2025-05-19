class ApplicationController < ActionController::API
  include ActionController::Cookies
  include ActionController::RequestForgeryProtection

  # CSRFトークンの設定
  protect_from_forgery with: :exception
  skip_before_action :verify_authenticity_token, if: :json_request?

  # セッションの設定
  before_action :set_csrf_cookie

  private

  def json_request?
    request.format.json?
  end

  def set_csrf_cookie
    cookies['CSRF-TOKEN'] = {
      value: form_authenticity_token,
      secure: Rails.env.production?,
      same_site: :lax
    }
  end

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    !!current_user
  end

  def logged_in_user
    unless logged_in?
      render json: { error: '認証が必要です' }, status: :unauthorized
    end
  end

  def log_in(user)
    session[:user_id] = user.id
  end

  def log_out
    session.delete(:user_id)
    @current_user = nil
  end

  def reset_session
    session.clear
  end

  def require_login
    unless logged_in?
      render json: { error: '認証が必要です' }, status: :unauthorized
    end
  end
end
