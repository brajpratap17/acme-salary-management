require "rails_helper"

RSpec.describe "config/database.yml" do
  def rendered_config
    yaml = ERB.new(Rails.root.join("config/database.yml").read).result
    YAML.safe_load(yaml, aliases: true)
  end

  describe "production" do
    it "connects only through DATABASE_URL, with no credentials in the file" do
      url = "postgres://user:secret@db.example.com:5432/acme"

      production = with_env("DATABASE_URL" => url) { rendered_config.fetch("production") }

      expect(production["url"]).to eq(url)
      expect(production.keys).not_to include("username", "password", "host", "port", "database")
    end
  end

  describe "development and test" do
    it "read PGHOST and PGPORT from the environment" do
      config = with_env("PGHOST" => "db.local", "PGPORT" => "6543") { rendered_config }

      %w[development test].each do |env|
        expect(config[env]).to include("host" => "db.local", "port" => 6543)
      end
    end

    it "default to the project's PostgreSQL 17 on localhost:5433, not a server on 5432" do
      config = with_env("PGHOST" => nil, "PGPORT" => nil) { rendered_config }

      expect(config["development"]).to include("host" => "localhost", "port" => 5433)
    end

    it "use separate databases" do
      config = rendered_config

      expect(config["development"]["database"]).not_to eq(config["test"]["database"])
    end
  end
end
