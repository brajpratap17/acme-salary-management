require "rails_helper"

RSpec.describe FrontendRouteConstraint do
  subject(:constraint) { described_class.new }

  def request_for(path, accept: "text/html")
    ActionDispatch::Request.new(Rack::MockRequest.env_for(path, "HTTP_ACCEPT" => accept))
  end

  it "matches HTML navigations to client-side routes" do
    expect(constraint.matches?(request_for("/"))).to be(true)
    expect(constraint.matches?(request_for("/employees/42"))).to be(true)
  end

  it "does not match API paths" do
    expect(constraint.matches?(request_for("/api"))).to be(false)
    expect(constraint.matches?(request_for("/api/v1/employees"))).to be(false)
  end

  it "does not match Rails internal paths" do
    expect(constraint.matches?(request_for("/rails/info/routes"))).to be(false)
  end

  it "matches app routes that merely start with the same letters as an excluded prefix" do
    expect(constraint.matches?(request_for("/apis-overview"))).to be(true)
  end

  it "matches clients that accept anything (curl, link previewers, uptime monitors)" do
    expect(constraint.matches?(request_for("/", accept: "*/*"))).to be(true)
    expect(constraint.matches?(request_for("/employees/42", accept: "*/*"))).to be(true)
  end

  it "does not match file requests even when the client accepts anything" do
    expect(constraint.matches?(request_for("/assets/missing.js", accept: "*/*"))).to be(false)
  end

  it "does not match non-HTML requests" do
    expect(constraint.matches?(request_for("/employees", accept: "application/json"))).to be(false)
    expect(constraint.matches?(request_for("/logo.png", accept: "image/png"))).to be(false)
  end
end
