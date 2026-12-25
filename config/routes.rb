Rails.application.routes.draw do
  root "companies#index"
  resources :companies, only: %i[index show]
  resources :complaints, only: :index

  namespace :api do
    namespace :v1 do
      resources :complaints, only: :index
      resources :companies, only: %i[index show]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
