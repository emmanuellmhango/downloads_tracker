Rails.application.routes.draw do
  get "sign_up", to: "users#new", as: :sign_up
  post "registration", to: "users#create"
  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  get "/total_downloads", to: "downloads#total_downloads", as: :total_downloads
  resources :downloads, defaults: { format: :json }
  # Defines the root path route ("/")
  root to: "downloads#index", defaults: { format: :json }
end
