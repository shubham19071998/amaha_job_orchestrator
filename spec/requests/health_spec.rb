require 'rails_helper'

RSpec.describe "Health API", type: :request do

  it "returns system health when services are healthy" do

    allow(REDIS).to receive(:ping).and_return("PONG")
    allow_any_instance_of(ActiveRecord::ConnectionAdapters::AbstractAdapter)
      .to receive(:active?).and_return(true)

    get "/health/detailed"

    expect(response).to have_http_status(:success)
  end

  it "returns 503 when redis is down" do

    allow(REDIS).to receive(:ping).and_raise(StandardError)

    get "/health/detailed"

    expect(response.status).to eq(503)
  end

  it "returns 503 when database is down" do
    # Simulate DB failure
    allow(ActiveRecord::Base.connection).to receive(:execute).with("SELECT 1").and_raise(StandardError)

    get "/health/detailed"

    expect(response.status).to eq(503)
    body = JSON.parse(response.body)
    expect(body["database"]).to eq("down")
    expect(body["redis"]).to eq("ok") # Assuming Redis is running
  end

end
