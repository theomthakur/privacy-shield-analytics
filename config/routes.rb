Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :analytics do
    resources :events, only: [:create]
    resources :export_requests, only: %i[create show]
    resources :deletion_requests, only: %i[create show]
    resources :rollups, only: [:index]
  end

end
