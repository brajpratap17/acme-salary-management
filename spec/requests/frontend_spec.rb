require "rails_helper"

RSpec.describe "React frontend shell" do
  let(:html_headers) { { "Accept" => "text/html" } }

  context "when the frontend has been built" do
    let(:build_dir) { Pathname.new(Dir.mktmpdir("frontend-dist")) }
    let(:index_html) { "<!doctype html><div id=\"root\"></div>" }

    before do
      build_dir.join("index.html").write(index_html)
      allow(Rails.configuration.x.frontend).to receive(:index_path).and_return(build_dir.join("index.html"))
    end

    after { FileUtils.remove_entry(build_dir) }

    it "serves the shell at the root path" do
      get "/", headers: html_headers

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/html")
      expect(response.body).to eq(index_html)
    end

    it "serves the shell for client-side routes so deep links work" do
      get "/employees/42/edit", headers: html_headers

      expect(response).to have_http_status(:ok)
      expect(response.body).to eq(index_html)
    end

    it "tells browsers to revalidate the shell so new deploys are picked up" do
      get "/", headers: html_headers

      expect(response.headers["Cache-Control"]).to eq("no-cache")
    end

    it "does not serve the shell for missing files" do
      get "/assets/missing.js"

      expect(response).to have_http_status(:not_found)
      expect(response.body).not_to eq(index_html)
    end
  end

  context "when the frontend has not been built" do
    before do
      allow(Rails.configuration.x.frontend).to receive(:index_path)
        .and_return(Rails.root.join("tmp/does-not-exist/index.html"))
    end

    it "returns 404 with build instructions" do
      get "/", headers: html_headers

      expect(response).to have_http_status(:not_found)
      expect(response.body).to include("npm run build")
    end
  end
end
