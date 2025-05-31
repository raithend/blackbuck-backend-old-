Rails.application.routes.draw do
  namespace :api, format: 'json' do
    namespace :v1 do
      post '/signup', to: 'registrations#create'
      get '/sessions', to: 'sessions#index'
      post '/login', to: 'sessions#create'
      delete '/logout', to: 'sessions#destroy'
      
      # resources :users, param: :account_id do
      #   member do
      #     get :followees
      #     get :followers
      #     post '/follow', to: 'follow_users#create'
      #     delete '/follow', to: 'follow_users#destroy'
      #   end
      # end
      
      # resources :posts do
      #   collection do
      #     get :all
      #     get :mine
      #   end
      #   # member do
      #   #   post 'like', to: 'likes#create'
      #   #   delete 'like', to: 'likes#destroy'
      #   #   post 'comments', to: 'comments#create'
      #   # end
      # end
      
      resources :users, only: %i[index update destroy], param: :account_id
      resources :account_activations, only: [:edit]
      resources :posts, only: %i[show create destroy]
      
      resources :classifications, only: [:show], param: :name do
      end
    end
  end
end
