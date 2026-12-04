Rails.application.routes.draw do
  # Health check for load balancers and uptime monitors: 200 if the app boots.
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      # API resources (e.g. employees) are added here.
    end

    # Unknown API paths answer with a JSON 404, never with the HTML app shell.
    match "(*path)", to: "errors#not_found", via: :all, format: false
  end

  # The React single-page app (built by Vite) owns every other HTML route.
  # Requests for files (e.g. /missing.js) are not HTML and fall through to 404.
  constraints(FrontendRouteConstraint.new) do
    root "frontend#index"
    get "*path", to: "frontend#index"
  end
end
