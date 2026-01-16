require "rails_helper"

RSpec.describe "Gateway::Transactions", type: :request do
  let(:provider_base) { Rails.configuration.x.provider_base_url }
  let(:public_base)   { Rails.configuration.x.public_base_url }

  it "returns redirect_url built from provider transaction_id" do
    stub_request(:post, "#{provider_base}/transactions/init")
      .to_return(
        status: 200,
        headers: { "Content-Type" => "application/json" },
        body: { transaction_id: "123", status: "pending" }.to_json
      )

    post "/gateway/transactions",
         params: { amount: 1000, currency: "EUR", id: "unique_id" },
         as: :json

    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json["redirect_url"]).to eq("#{public_base}/transactions/auth/123")
  end

  it "returns 400 on invalid request" do
    post "/gateway/transactions", params: { amount: 1000 }, as: :json
    expect(response).to have_http_status(:bad_request)
  end

  it "returns 502 if provider init fails" do
    stub_request(:post, "#{provider_base}/transactions/init")
      .to_return(status: 500, body: "")

    post "/gateway/transactions",
         params: { amount: 1000, currency: "EUR", id: "unique_id" },
         as: :json

    expect(response).to have_http_status(:bad_gateway)
  end
end
