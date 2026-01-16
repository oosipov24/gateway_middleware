require "rails_helper"

RSpec.describe "Transactions auth", type: :request do
  let(:provider_base) { Rails.configuration.x.provider_base_url }

  it "renders success when provider returns status success" do
    stub_request(:put, "#{provider_base}/transactions/auth/123")
      .to_return(
        status: 200,
        headers: { "Content-Type" => "application/json" },
        body: { status: "success" }.to_json
      )

    get "/transactions/auth/123"
    expect(response).to have_http_status(:ok)
    expect(response.body).to eq("success")
  end

  it "renders failed on non-2xx provider response" do
    stub_request(:put, "#{provider_base}/transactions/auth/123")
      .to_return(status: 403, body: "")

    get "/transactions/auth/123"
    expect(response.body).to eq("failed")
  end

  it "renders failed when provider returns status failed" do
    stub_request(:put, "#{provider_base}/transactions/auth/123")
      .to_return(
        status: 200,
        headers: { "Content-Type" => "application/json" },
        body: { status: "failed" }.to_json
      )

    get "/transactions/auth/123"
    expect(response.body).to eq("failed")
  end
end
