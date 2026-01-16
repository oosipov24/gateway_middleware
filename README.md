# Gateway Middleware (Ruby on Rails)

Small Ruby on Rails middleware sitting between a **Gateway** and a **Provider**.

The user interacts only with the Gateway. The Gateway talks to this middleware, and the middleware talks to the Provider.

## Flow overview

### 1) Gateway → Middleware (init)
1. Gateway calls:
   - `POST /gateway/transactions`
   - JSON body example: `{ "amount": 1000, "currency": "EUR", "id": "unique_id" }`
2. Middleware forwards to Provider:
   - `POST {PROVIDER_BASE_URL}/transactions/init`
   - expects: `{ "transaction_id": "123", "status": "pending" }`
3. Middleware builds its own redirect URL:
   - `{PUBLIC_BASE_URL}/transactions/auth/:transaction_id`
4. Middleware returns to Gateway:
   - `{ "redirect_url": "https://our-app.test/transactions/auth/123" }`

### 2) User → Middleware → Provider (auth)
1. User is redirected by Gateway to:
   - `GET /transactions/auth/:id`
2. Middleware calls Provider:
   - `PUT {PROVIDER_BASE_URL}/transactions/auth/:id`
3. Middleware renders:
   - `success` when Provider responds with HTTP 200 and `{ "status": "success" }`
   - otherwise `failed`

## Endpoints

- `POST /gateway/transactions` (Gateway-facing)
- `GET  /transactions/auth/:id` (User-facing)

## Configuration

This app uses environment variables:

- `PROVIDER_BASE_URL` (default: `https://provider.example.com`)
- `PUBLIC_BASE_URL`   (default: `https://our-app.test`)

### Windows PowerShell (current session)
```powershell
$env:PROVIDER_BASE_URL="https://provider.example.com"
$env:PUBLIC_BASE_URL="https://our-app.test"
```
## Security considerations (identified issues)

1. **No authentication between Gateway and middleware**  
   `POST /gateway/transactions` should be protected (API key or HMAC signature).

2. **Potential ID enumeration / IDOR risk**  
   If `transaction_id` is predictable, `/transactions/auth/:id` can be guessed.  
   Consider signed tokens or server-side validation.

3. **Missing idempotency**  
   Repeated init requests with the same `id` may create multiple provider transactions.  
   Store mapping `id → transaction_id` to ensure idempotency.
