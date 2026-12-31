# API Reference

Base URL: `http://<host>:<port>` (development), `https://<domain>` (production).
This API is read-only and exposes exactly one endpoint.

## Authentication

Every request must send the API key in the `X-API-Key` header. The value lives
in the backend `.env` file (`EMPLOYEE_API_KEY`); see `backend/.env.example`.
The middleware compares it timing-safely (`hash_equals`).

## Endpoints

### List employees

```
GET /api/v1/employees
```

| Header | Required | Value |
|---|---|---|
| `Accept` | yes | `application/json` |
| `X-API-Key` | yes | the value of backend `EMPLOYEE_API_KEY` |

Request body: none. Query parameters: none (filters run client-side).

#### Success 200

```json
{
  "success": true,
  "message": "Employees fetched successfully.",
  "data": [
    {
      "id": 1,
      "employee_code": "EMP-1001",
      "name": "Aarav Sharma",
      "email": "aarav.sharma@nimbusforge.in",
      "designation": "Senior Software Engineer",
      "department": "Engineering",
      "joining_date": "2016-12-31",
      "is_active": true,
      "is_highlighted": true,
      "years_of_service": 10
    }
  ],
  "meta": { "total": 20 }
}
```

The `data` array holds all employees in name order. `is_highlighted` and
`years_of_service` are computed by `EmployeeService` (Asia/Kolkata "today"),
never stored. Real sample captured live on 2026-12-31 — boundary rows:

| Employee | joining_date | years | is_highlighted | Why |
|---|---|---|---|---|
| Karthik Menon (EMP-1007) | 2021-12-30 | 5 | `true` | 5 years + 1 day |
| Divya Krishnan (EMP-1009) | 2021-12-31 | 5 | `false` | exactly 5 years today |
| Vikram Singh (EMP-1005) | 2020-02-29 | 6 | `true` | leap-day joiner, no overflow |

#### Errors

All errors share `{ "success": false, "message": "..." }` with the correct
HTTP status. Live-verified examples:

```json
// 401 - key header missing
{ "success": false, "message": "API key is missing. Send it in the X-API-Key header." }

// 401 - key wrong
{ "success": false, "message": "API key is invalid." }

// 405 - anything but GET
{ "success": false, "message": "HTTP method not allowed. This API is read-only." }

// 404 - unknown /api/v1 path (JSON exception renderer)
{ "success": false, "message": "Resource not found." }
```

Rate limiting: 60 requests/minute per IP (configurable via
`API_RATE_LIMIT_PER_MINUTE`). Exceeding it returns **429** with the same error
envelope.

> Dev-only extra: the Laravel 13 skeleton ships [Laravel Boost](https://laravel.com/docs/boost)
> dev tooling, which registers `POST /_boost/browser-logs` in local/debug
> environments only (see `vendor/laravel/boost/src/BoostServiceProvider.php`).
> With `APP_ENV=production` / `APP_DEBUG=false` it is absent and the API
> surface is exactly the one endpoint above.

#### Response headers (live-verified)

```
Content-Type: application/json
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
Referrer-Policy: no-referrer
Cache-Control: no-store, private
```

## CORS

Only origins listed in `CORS_ALLOWED_ORIGINS` (backend `.env`) may call the
API; default is `http://localhost:3000,http://localhost:8080`.

## curl examples

```bash
# success (substitute your key and port)
curl -H "Accept: application/json" \
     -H "X-API-Key: $EMPLOYEE_API_KEY" \
     http://127.0.0.1:8010/api/v1/employees

# missing key  -> 401
curl -H "Accept: application/json" http://127.0.0.1:8010/api/v1/employees

# wrong key    -> 401
curl -H "Accept: application/json" -H "X-API-Key: nope" \
     http://127.0.0.1:8010/api/v1/employees
```

## Security notes (read before shipping)

- The API is deliberately read-only: no write endpoints exist, and POST et al.
  answer 405 before touching the database.
- A key compiled into a mobile binary **can be extracted** by a determined
  attacker, whatever obfuscation is applied. This design is honest about that:
  the key gates casual abuse, rate limiting blunts scraping, and real
  production needs per-user authentication such as Laravel Sanctum tokens.
- Production checklist: HTTPS only (`APP_DEBUG=false`, no stack traces, the
  mobile client refuses plain HTTP in release builds), rotate the key, keep the
  CORS allow-list tight, and put the API behind a reverse proxy with TLS.
