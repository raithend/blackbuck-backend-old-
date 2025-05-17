module Api
  module V1
    class SessionsController < ApplicationController
      def index
        if logged_in?
          render json: {
            id: current_user.id,
            account_id: current_user.account_id,
            username: current_user.username
          }, status: :ok
        else
          render json: { error: '認証が必要です' }, status: :unauthorized
        end
      end

      def create
        supabase_service = SupabaseAuthService.new
        jwt_token = request.headers['Authorization']&.split(' ')&.last

        begin
          if jwt_token && supabase_service.verify_user(jwt_token)
            user = User.find_by(uuid: supabase_service.get_user_id(jwt_token))
            if user
              log_in(user)
              render json: {
                message: 'ログイン成功',
                user: {
                  id: user.id,
                  account_id: user.account_id,
                  username: user.username
                }
              }, status: :ok
            else
              render json: { error: 'ユーザーが見つかりません' }, status: :not_found
            end
          else
            render json: { error: '認証に失敗しました' }, status: :unauthorized
          end
        rescue StandardError => e
          render json: { error: '認証エラーが発生しました', details: e.message }, status: :unauthorized
        end
      end

      def destroy
        log_out
        head :no_content
      end
    end
  end
end
