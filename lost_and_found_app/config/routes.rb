Rails.application.routes.draw do
  get 'home/index'
  devise_for :users
  namespace :admin do
    resources :staff, only: %i[new create index]
    resources :announcements, only: %i[index create destroy]
  end
  resources :items do
    resources :claims, only: %i[new create]
  end
  resources :claims, only: %i[index show edit update destroy]
  resources :users
  resources :facilities
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  root "home#index"
end
