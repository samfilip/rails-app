require "rails_helper"

RSpec.describe "Orders", type: :request do
  describe "POST /order" do
    let(:headers) { { "CONTENT_TYPE" => "application/json", "ACCEPT" => "application/json" } }

    it "returns a successful order response" do
      payload = {
        items: [
          { item_id: 1, qty: 2 },
          { item_id: 2, qty: 1 },
          { item_id: 3, qty: 1 }
        ]
      }

      post "/order", params: payload.to_json, headers: headers

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      expect(body).to include(
        "subtotal_cents",
        "discount_cents",
        "total_cents",
        "estimated_prep_seconds",
        "prep_schedule"
      )
      expect(body["prep_schedule"]).to be_an(Array)
    end

    it "returns bad request for unknown item" do
      payload = {
        items: [
          { item_id: 999, qty: 1 }
        ]
      }

      post "/order", params: payload.to_json, headers: headers

      expect(response).to have_http_status(:bad_request)
      body = JSON.parse(response.body)
      expect(body["error"]).to be_present
    end
  end
end
