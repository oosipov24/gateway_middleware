module Gateway
  class TransactionsController < ApplicationController
    protect_from_forgery with: :null_session

    def create
      payload = request.request_parameters.presence || {}

      unless payload.key?("id") && payload.key?("amount") && payload.key?("currency")
        return render json: { error: "invalid_request" }, status: :bad_request
      end

      init = ProviderClient.new.init_transaction(payload)
      redirect_url = "#{Rails.configuration.x.public_base_url}#{transaction_auth_path(init[:transaction_id])}"

      render json: { redirect_url: redirect_url }, status: :ok
    rescue ProviderClient::Error
      render json: { error: "provider_error" }, status: :bad_gateway
    end
  end
end
