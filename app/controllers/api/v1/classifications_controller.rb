module Api
  module V1
    class ClassificationsController < ApplicationController
      def show
        # パラメーターから分類名を取得
        synonym = params[:name]
      
        # 全ての投稿からclassificationの値を取得
        classifications = Post.pluck(:classification).compact.uniq
      
        # Claude APIに送信するプロンプトを作成
        prompt = <<~PROMPT
          以下の分類名の配列から、「#{synonym}」に一致する要素のみを抽出してください。
          完全一致、部分一致、同義語など、関連する分類名も含めてください。
          結果は配列形式で返してください。
          説明文は含めないでください。
      
          分類名の配列：
          #{classifications.to_json}
        PROMPT
      
        # Claude APIにリクエストを送信
        begin
          response = HTTParty.post(
            'https://api.anthropic.com/v1/messages',
            headers: {
              'Content-Type' => 'application/json',
              'x-api-key' => ENV['ANTHROPIC_API_KEY'],
              'anthropic-version' => '2023-06-01'
            },
            body: {
              model: 'claude-sonnet-4-20250514',
              max_tokens: 1000,
              messages: [
                {
                  role: 'user',
                  content: prompt
                }
              ]
            }.to_json
          )

          Rails.logger.debug "Claude API Response: #{response.body}"

          if response.success?
            # Claudeのレスポンスから配列を抽出
            begin
              result = JSON.parse(response.body)
              Rails.logger.debug "Parsed Result: #{result.inspect}"
              
              if result['content'].nil? || result['content'][0].nil? || result['content'][0]['text'].nil?
                render json: { error: 'Claude APIからのレスポンスの形式が不正です' }, status: :internal_server_error
                return
              end

              # テキストから配列を抽出
              text = result['content'][0]['text']
              # 配列の文字列表現を探す
              if text =~ /\[(.*?)\]/
                array_str = $1
                # カンマで分割して配列に変換
                matched_classifications = array_str.split(',').map { |s| s.strip.gsub(/^"|"$/, '') }
                Rails.logger.debug "Matched Classifications: #{matched_classifications.inspect}"
                
                # マッチした分類名に関連する投稿を取得
                posts = Post.where(classification: matched_classifications)
                           .includes(:user, :post_images)
                           .order(created_at: :desc)

                # レスポンスの作成
                response_data = {
                  posts: posts.map { |post| 
                    {
                      id: post.id,
                      content: post.content,
                      location: post.location,
                      classification: post.classification,
                      created_at: post.created_at,
                      user: {
                        id: post.user.id,
                        name: post.user.name
                      },
                      post_images: post.post_images.map { |image| 
                        {
                          id: image.id,
                          url: image.url
                        }
                      }
                    }
                  }
                }
                
                render json: response_data
                return
              else
                render json: { error: 'Claude APIからのレスポンスに配列が見つかりませんでした' }, status: :internal_server_error
                return
              end
            rescue JSON::ParserError => e
              Rails.logger.error "JSON Parse Error: #{e.message}"
              render json: { error: 'Claude APIからのレスポンスの解析に失敗しました' }, status: :internal_server_error
              return
            end
          else
            error_response = JSON.parse(response.body)
            error_message = if error_response['error'] && error_response['error']['message']
              case error_response['error']['message']
              when /credit balance is too low/
                'APIクレジット残高が不足しています。管理者にお問い合わせください。'
              else
                'Claude APIからのレスポンスの取得に失敗しました'
              end
            else
              'Claude APIからのレスポンスの取得に失敗しました'
            end

            Rails.logger.error "Claude API Error: #{response.code} - #{response.body}"
            render json: { error: error_message }, status: :service_unavailable
            return
          end
        rescue => e
          Rails.logger.error "Unexpected Error: #{e.message}\n#{e.backtrace.join("\n")}"
          render json: { error: '予期せぬエラーが発生しました' }, status: :internal_server_error
          return
        end
      end

      private

      def classification_params
        params.require(:classification).permit(:name, :scientific_name, :rank, :parent_id)
      end
    end
  end
end 