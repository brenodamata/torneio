Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Root path
  root "tournaments#index"

  # Top-level resources
  resources :players

  # Tournaments and nested resources
  resources :tournaments do
    resources :categories, shallow: true do
      member do
        post :advance_phase
      end
      resources :groups, shallow: true do
        post :generate, on: :collection
        delete :destroy_all, on: :collection
      end
      resources :brackets, shallow: true, only: [:show, :create]
      resources :team_category_registrations, only: [:create, :destroy]
    end
    resources :teams do
      resources :team_players, only: [:create, :destroy]
    end
    resources :courts
  end
  
  # ActionCable
  mount ActionCable.server => '/cable'

  resources :group_matches, only: [:update]
  resources :bracket_matches, only: [:update]

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
