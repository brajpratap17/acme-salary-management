require "rails_helper"

RSpec.describe "Database connection" do
  let(:connection) { ActiveRecord::Base.connection }

  it "connects to PostgreSQL" do
    expect(connection.adapter_name).to eq("PostgreSQL")
    expect(connection.select_value("SELECT 1")).to eq(1)
  end

  it "runs PostgreSQL 17, matching the Heroku Postgres version we provision" do
    expect(connection.database_version / 10_000).to eq(17)
  end

  it "uses UTF-8 encoding" do
    expect(connection.encoding).to eq("UTF8")
  end

  it "uses the dedicated test database" do
    expect(connection.current_database).to eq("acme_salary_management_test")
  end
end
