Rails.application.routes.draw do
  # Health check for load balancers and uptime monitors: 200 if the app boots.
  get "up" => "rails/health#show", as: :rails_health_check
end
