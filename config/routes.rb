Rails.application.routes.draw do
  if Rails.env.development? && defined?(LetterOpenerWeb)
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end

  get "signup", to: "registrations#new"
  post "signup", to: "registrations#create"
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"
  get "logout", to: "sessions#destroy"
  match "/users/sign_out", to: "sessions#destroy", via: %i[get delete]

  resource :profile, only: %i[show edit update destroy]
  resources :password_resets, only: %i[new create edit update], param: :token

  root "dashboard#show"
  resource :budget, only: :update
  resources :expense_transactions, only: :create do
    collection do
      post :sync_upi
    end
  end
  resources :notifications, only: :index
  namespace :admin do
    root "dashboard#index"
    resources :users
    resources :budgets
    resources :expense_transactions
    resources :notifications
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
