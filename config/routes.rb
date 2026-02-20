Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  devise_for :users,
  controllers: { sessions: "users/sessions", passwords: "users/passwords" },
  path: "auth",
  path_names: { sign_in: "login", sign_out: "logout", password: "password" }
  
  # Defines the root path route ("/")
  root "home#index"
  get :dashboard, to: "dashboards#index"
  resources :users
  resources :products do
    resources :stock_movements, only: [:new, :create]
  end
  resources :stock_movements, only: [:index, :show, :edit, :update, :destroy] 
end
