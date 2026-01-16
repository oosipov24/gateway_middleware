class ProviderClient
  class Error < StandardError; end

  def initialize(base_url: Rails.configuration.x.provider_base_url)
    @conn = Faraday.new(url: base_url) do |f|
      f.request :json
      f.response :json, content_type: /\bjson$/
      f.adapter Faraday.default_adapter
    end
  end

  def init_transaction(payload)
    resp = @conn.post("/transactions/init", payload)
    raise Error, "Provider init failed: #{resp.status}" unless resp.success?

    body = resp.body || {}
    txid = body["transaction_id"]
    raise Error, "Missing transaction_id" if txid.to_s.strip.empty?

    { transaction_id: txid, status: body["status"] }
  rescue Faraday::Error => e
    raise Error, "Provider init error: #{e.class}"
  end

  def auth_transaction(id)
    resp = @conn.put("/transactions/auth/#{id}")
    return { ok: false } unless resp.success?

    body = resp.body || {}
    { ok: body["status"] == "success" }
  rescue Faraday::Error
    { ok: false }
  end
end
