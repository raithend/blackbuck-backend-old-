module Api
  module V1
    class RegistrationsController < ApplicationController
      def create
        # Supabaseの認証を確認
        supabase_service = SupabaseAuthService.new
        # Authorizationヘッダーからトークンを取得
        jwt_token = request.headers['Authorization']&.split(' ')&.last
        
        begin
          unless supabase_service.verify_user(jwt_token)
            return render json: { error: 'Invalid JWT token' }, status: :unauthorized
          end
        rescue StandardError => e
          return render json: { error: '認証エラーが発生しました', details: e.message }, status: :unauthorized
        end

        # ユーザーの作成
        user = User.new(user_params)
        if user.save
          # ログイン処理を追加
          session = user.sessions.create!(
            token: SecureRandom.hex(32),
            expires_at: 30.days.from_now
          )
          log_in(user)
        end

        if user.save
          render json: {
            message: 'ユーザー登録が完了しました',
            user: {
              id: user.id,
              uuid: user.uuid,
              account_id: user.account_id,
              name: user.name
            }
          }, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def user_params
        params.require(:registration).permit(:uuid, :account_id, :name)
      end
    end
  end
end 