Rails.application.routes.draw do
  namespace :api, format: 'json' do
    namespace :v1 do
      post '/signup', to: 'registrations#create'
      get '/sessions', to: 'sessions#index'
      post '/login', to: 'sessions#create'
      delete '/logout', to: 'sessions#destroy'
      resources :users, param: :account_id do
        member do
          get :followees, :followers
          post '/follow', to: 'follow_users#create'
          delete '/follow', to: 'follow_users#destroy'
        end
      end
      resources :posts do
        collection do
          get :all, :mine
        end
        member do
          post 'like', to: 'likes#create'
          delete 'like', to: 'likes#destroy'
          post 'comments', to: 'comments#create'
          # delete 'comments', to: 'comments#destroy'
        end
      end
      resources :users, only: %i[index show], param: :account_id
      resources :account_activations, only: [:edit]
      resources :posts, only: %i[index show create destroy]
      resources :classifications, only: [:index, :show, :create, :update, :destroy], param: :name do
        collection do
          get :check_relationship
          get :wikipedia_classification
        end
      end
    end
  end
end
