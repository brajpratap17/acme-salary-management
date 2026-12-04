# Serves the React app shell (index.html) for client-side routes, so a single
# Heroku app hosts both the API and the frontend on one origin (no CORS).
#
# The shell is kept outside public/ on purpose: files in public/ are cached for
# a year, while the shell must be revalidated on every load so a new deploy is
# picked up immediately. Its fingerprinted JS/CSS live in public/assets/.
#
# Inherits from ActionController::API directly (not ApplicationController) so
# API-only concerns such as authentication never block loading the app shell.
class FrontendController < ActionController::API
  def index
    index_path = Rails.configuration.x.frontend.index_path

    if File.file?(index_path)
      response.headers["Cache-Control"] = "no-cache"
      send_file index_path, type: "text/html; charset=utf-8", disposition: "inline"
    else
      render plain: "Frontend not built. Run `npm run build` from the project root.",
             status: :not_found
    end
  end
end
