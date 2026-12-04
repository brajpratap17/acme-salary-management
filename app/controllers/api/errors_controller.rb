module Api
  # Fallback for API paths that match no route.
  #
  # Establishes the API's error envelope:
  #   { "error": { "code": "not_found", "message": "..." } }
  class ErrorsController < ApplicationController
    def not_found
      render json: {
        error: {
          code: "not_found",
          message: "No API route matches #{request.request_method} #{request.path}"
        }
      }, status: :not_found
    end
  end
end
