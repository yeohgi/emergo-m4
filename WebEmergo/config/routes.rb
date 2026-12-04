Rails.application.routes.draw do

  resources :users

  # Games
  get "games/new", to: "games#new", as: :new_game
  post "games", to: "games#create", as: :games
  get "games/:id", to: "games#show", as: :game

  # Rules page
  get "rules", to: "rules#show", as: :rules

  # Game Actions
  patch "games/:id/place", to: "games#place", as: :place_game
  patch "games/:id/move", to: "games#move", as: :move_game
  patch "games/:id/capture", to: "games#capture", as: :capture_game

  # Invites
  patch "games/:id/accept", to: "games#accept", as: :accept_game
  patch "games/:id/decline", to: "games#decline", as: :decline_game

  # Hello World (lol)
  get "hello/index"

  # Sign Up
  get "signup", to: "users#new"

  # Sign In
  get "signin", to: "sessions#new"
  post "signin", to: "sessions#create"

  # Home
  get "home", to: "home#index"

  # Sign Out
  delete "signout", to: "sessions#destroy"

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "sessions#new"
end
