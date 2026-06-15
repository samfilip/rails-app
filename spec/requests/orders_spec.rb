require "rails_helper"

RSpec.describe "Orders", type: :request do
  describe "POST /order" do
    let(:headers) { { "CONTENT_TYPE" => "application/json", "ACCEPT" => "application/json" } }

    def post_order(payload)
      post "/order", params: payload.to_json, headers: headers
    end

    it "returns a successful order with correct totals and prep schedule" do
      post_order(items: [
        { item_id: 1, qty: 2 },
        { item_id: 2, qty: 1 },
        { item_id: 3, qty: 1 }
      ])

      expect(response).to have_http_status(:ok)

      body = JSON.parse(response.body)
      expect(body["subtotal_cents"]).to eq(2696)
      expect(body["discount_cents"]).to eq(270)
      expect(body["total_cents"]).to eq(2426)

      expect(body["estimated_prep_seconds"]).to eq(180)
      expect(body["prep_schedule"]).to eq([ [ 1, 180 ], [ 2, 135 ] ])
    end

    it "does not apply a discount below the threshold" do
      post_order(items: [ { item_id: 2, qty: 1 } ])

      body = JSON.parse(response.body)
      expect(body["subtotal_cents"]).to eq(399)
      expect(body["discount_cents"]).to eq(0)
      expect(body["total_cents"]).to eq(399)
    end

    it "sorts prep_schedule in descending order by load" do
      post_order(items: [ { item_id: 1, qty: 3 }, { item_id: 2, qty: 1 } ])

      loads = JSON.parse(response.body)["prep_schedule"].map { |_station, load| load }
      expect(loads).to eq(loads.sort.reverse)
    end

    it "returns 400 when items is missing" do
      post_order({})
      expect(response).to have_http_status(:bad_request)
      expect(JSON.parse(response.body)["error"]).to be_present
    end

    it "returns 400 when items is empty" do
      post_order(items: [])
      expect(response).to have_http_status(:bad_request)
    end

    it "returns 400 when qty is not a positive integer" do
      post_order(items: [ { item_id: 1, qty: 0 } ])
      expect(response).to have_http_status(:bad_request)
    end

    it "returns 400 for an unknown item" do
      post_order(items: [ { item_id: 999, qty: 1 } ])
      expect(response).to have_http_status(:bad_request)
      expect(JSON.parse(response.body)["error"]).to be_present
    end
  end
end
