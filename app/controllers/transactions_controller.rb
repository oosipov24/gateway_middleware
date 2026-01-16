class TransactionsController < ApplicationController
  def auth
    result = ProviderClient.new.auth_transaction(params[:id].to_s)
    render plain: (result[:ok] ? "success" : "failed"), status: :ok
  end
end
