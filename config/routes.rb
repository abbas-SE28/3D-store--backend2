Rails.application.routes.draw do
  # API V1 routes
  namespace :api do
    namespace :v1 do
      # User routes
      post 'signup', to: 'users#create'
      get 'me', to: 'users#show'
      patch 'me', to: 'users#update'

      # Session routes
      post 'login', to: 'sessions#create'
      delete 'logout', to: 'sessions#destroy'

      # Password reset routes
      post 'password/reset', to: 'passwords#create'
      patch 'password/reset', to: 'passwords#update'

      # Categories routes
      resources :categories, only: [:index, :show]

      # Products routes
      resources :products, only: [:index, :show]

      # Custom product request routes
      resources :custom_product_requests, only: [:create, :show]

      # Cart routes
      post 'cart', to: 'carts#create'
      get 'cart/:cart_id', to: 'carts#show'
      post 'cart/:cart_id/items', to: 'carts#add_item'
      patch 'cart/:cart_id/items/:id', to: 'carts#update_item'
      delete 'cart/:cart_id/items/:id', to: 'carts#remove_item'
      patch 'cart/:cart_id/attach_user', to: 'carts#attach_user'
      post 'cart/:cart_id/checkout', to: 'carts#checkout'

      # Orders routes
      resources :orders, only: [:index, :show, :create]

      # Locale routes
      get 'locales', to: 'locales#index'
      post 'locales/set', to: 'locales#set_locale'
      patch 'locales/user_preference', to: 'locales#update_user_preference'
    end
  end

  # Admin routes namespace stays outside of api/v1
  namespace :admin do
    get 'online', to: 'online#index'
    get 'online/show', to: 'online#show'
    delete 'online/cleanup', to: 'online#cleanup'
    resources :dashboard, only: [:index, :show]
    resources :categories do
      member do
        patch :toggle_status
      end
    end
    
    resources :products do
      member do
        patch :toggle_status
        patch :toggle_featured
      end
      resources :stocks
    end

    resources :orders do
      member do
        patch :confirm
        patch :fulfill
        patch :cancel
        patch :unfulfill
      end
    end

    resources :custom_product_requests do
      member do
        patch :set_price
        patch :approve
        patch :reject
      end
    end
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
