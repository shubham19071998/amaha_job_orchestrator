require 'rails_helper'

RSpec.describe "Jobs API", type: :request do
  let!(:client) { Client.create!(name: "nike", concurrency_limit: 2) }

  describe "POST /jobs" do

    it "creates a job successfully" do
      post "/jobs", params: {
        job: {
          client_id: client.id,
          priority: "high",
          workload: "scrape_task"
        }
      }

      expect(response).to have_http_status(:accepted)

      body = JSON.parse(response.body)

      expect(body["status"]).to eq("queued")
      expect(Job.count).to eq(1)
    end

    it "creates a low priority job" do
      post "/jobs", params: {
        job: {
          client_id: client.id,
          priority: "low",
          workload: "scrape_task"
        }
      }

      expect(response).to have_http_status(:accepted)

      body = JSON.parse(response.body)

      expect(body["status"]).to eq("queued")
      expect(Job.last.priority).to eq("low")
    end

    it "returns error for invalid priority" do
      post "/jobs", params: {
        job: {
          client_id: client.id,
          priority: "invalid_priority",
          workload: "scrape_task"
        }
      }

      expect(response).to have_http_status(:unprocessable_entity)

      body = JSON.parse(response.body)

      expect(body["error"]).to include("not a valid priority")
    end

    it "returns 404 when client does not exist" do
      post "/jobs", params: {
        job: {
          client_id: 9999,
          priority: "high",
          workload: "scrape_task"
        }
      }

      expect(response).to have_http_status(:not_found)
    end

    it "returns 400 when job params are missing" do
      post "/jobs", params: {}

      expect(response).to have_http_status(:bad_request)
    end

  end
end
