require "rails_helper"

RSpec.describe "Unknown API routes" do
  it "returns a JSON 404 in the API error format" do
    get "/api/v1/does-not-exist"

    expect(response).to have_http_status(:not_found)
    expect(response.media_type).to eq("application/json")
    expect(response.parsed_body).to eq(
      "error" => {
        "code" => "not_found",
        "message" => "No API route matches GET /api/v1/does-not-exist"
      }
    )
  end

  it "applies to every HTTP method" do
    delete "/api/v1/employees/1"

    expect(response).to have_http_status(:not_found)
    expect(response.parsed_body.dig("error", "message")).to eq("No API route matches DELETE /api/v1/employees/1")
  end

  it "returns JSON, not the frontend shell, even when the client asks for HTML" do
    get "/api", headers: { "Accept" => "text/html" }

    expect(response).to have_http_status(:not_found)
    expect(response.media_type).to eq("application/json")
  end
end
