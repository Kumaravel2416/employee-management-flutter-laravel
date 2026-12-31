# Employee Management — Laravel + Flutter

A small, complete employee directory: a read-only **Laravel 13 API** serves
seeded employees and computes a service-anniversary rule; a **Flutter** app
renders them in a responsive Material 3 grid, highlighting in **green** every
employee who is **active** and has completed **more than 5 years** of service.

Built as a specification-driven interview assessment: every requirement lives
in [`docs/SPEC.md`](docs/SPEC.md), every claim about tests comes from a real
run, and the whole repository is meant to be read, run and explained.

```
employee-management/
  backend/    Laravel 13 API (PHP 8.4, SQLite, single GET endpoint)
  mobile/     Flutter app (MVVM with Bloc + Cubit, Material 3)
  docs/       SPEC, ARCHITECTURE, API, TEST_SCENARIOS, INTERVIEW_NOTES
```

## The business rule

```
is_highlighted = is_active AND joining_date < today(Asia/Kolkata) − 5 years
```

Exactly 5 years today → **not** highlighted; 5 years + 1 day → highlighted.
Leap-day joiners are handled without date overflow. The rule lives in exactly
one place, `backend/app/Services/EmployeeService.php`; the app only reads the
flag. `years_of_service` = completed whole years.

## Prerequisites

| Tool | Version used |
|---|---|
| PHP | 8.4 |
| Composer | 2.x |
| Laravel | 13.x (`composer create-project`, latest stable) |
| SQLite | 3.x (file database, created automatically) |
| Flutter | 3.41 stable (Dart 3.11) |
| Android SDK / Xcode | only needed to run the app on a device |

## 1. Backend setup

```bash
cd backend
composer install
cp .env.example .env          # then edit the values below
php artisan key:generate
php artisan migrate --seed    # SQLite file + 20 fictional employees
php artisan serve --port=8000 # use another port if 8000 is taken
```

`.env` values that matter:

```ini
APP_TIMEZONE=Asia/Kolkata          # the rule's definition of "today"
EMPLOYEE_API_KEY=<long-random>     # sent by the app as X-API-Key
API_RATE_LIMIT_PER_MINUTE=60
CORS_ALLOWED_ORIGINS=http://localhost:3000,http://localhost:8080
APP_DEBUG=true                     # development only!
```

**Production hardening:** set `APP_DEBUG=false` (stack traces must never
leak), serve over HTTPS, rotate the key, and keep the CORS list tight. Even
with debug off, all API errors return the documented JSON envelope.

Verify:

```bash
curl -H "Accept: application/json" -H "X-API-Key: $EMPLOYEE_API_KEY" \
     http://127.0.0.1:8000/api/v1/employees
```

Full contract, error envelopes and security notes: [`docs/API.md`](docs/API.md).

## 2. Mobile setup and run

```bash
cd mobile
flutter pub get
```

The app takes **all** configuration from `--dart-define` — there are no
hard-coded URLs or keys in the Dart source:

```bash
flutter run \
  --dart-define=API_BASE_URL=http://10.0.2.2:8000 \
  --dart-define=API_KEY=<same value as backend .env>
```

Base URL by target:

| Target | Base URL | Why |
|---|---|---|
| Android emulator | `http://10.0.2.2:8000` | 10.0.2.2 is the emulator's alias for your machine's localhost |
| iOS simulator | `http://127.0.0.1:8000` | the simulator shares the host network |
| Physical device | `http://<your-LAN-IP>:8000` | same Wi-Fi; use your Mac's IP, e.g. `192.168.x.x` |
| Production | `https://your-domain` | required: release builds refuse plain HTTP |

Plain HTTP is allowed **only in debug builds**. `createApiClient`
(`mobile/lib/core/network/api_client.dart`) throws if a release build is given
an `http://` URL, and the Android debug manifest enables cleartext for debug
builds only (the main manifest keeps it off).

### Release build

```bash
flutter build apk --release \
  --dart-define=API_BASE_URL=https://your-domain \
  --dart-define=API_KEY=<production-key> \
  --obfuscate --split-debug-info=build/symbols
```

Keep `build/symbols/` private: it is what lets you de-obfuscate a release
crash report. (Substitute `flutter build ipa` for iOS.)

> **Honest security note:** any API key compiled into a mobile binary can be
> extracted by a determined attacker, with or without obfuscation. This design
> uses the key to gate casual abuse and rate limiting to blunt scraping; real
> production needs per-user authentication (e.g. Laravel Sanctum tokens).

## 3. Tests

```bash
# Backend: 21 tests / 68 assertions (rule matrix + API contract)
cd backend && php artisan test --compact
vendor/bin/pint --dirty            # style check - clean

# Mobile: 112 tests (unit, bloc, widget, layout) + analyzer
cd mobile && flutter analyze       # no issues
flutter test                       # all pass
```

What's covered and how each scenario maps to a test — including the frozen
boundary dates and the manual checks — is tabulated in
[`docs/TEST_SCENARIOS.md`](docs/TEST_SCENARIOS.md).

## 4. Troubleshooting

| Symptom | Cause and fix |
|---|---|
| App shows the error view immediately | API key mismatch: `API_KEY` dart-define must equal backend `EMPLOYEE_API_KEY`; check the key with curl first |
| "Connection refused" on the Android emulator | Use `10.0.2.2`, not `127.0.0.1` — the emulator's loopback is the device itself |
| Android release build fails with "Refusing to use plain HTTP" | Intentional: release builds need an `https://` `API_BASE_URL` |
| Cleartext blocked on an older Android debug build | `usesCleartextTraffic` is already on in the debug manifest; clean and rebuild (`flutter clean`) |
| iOS simulator cannot reach the API | Confirm `127.0.0.1` and that Laravel is actually serving; `NSAllowsLocalNetworking` is already set in `Info.plist` |
| Physical device cannot connect | Device and computer must share Wi-Fi; use the LAN IP; check your firewall |
| 429 responses while developing | You hit the rate limit (60/min) — raise `API_RATE_LIMIT_PER_MINUTE` locally |
| Empty list on first run | Run `php artisan migrate --seed` — the endpoint returns `data: []` until seeded (the app shows a "No employees yet" state with a Refresh action) |
| Port 8000 already in use | Serve on another port (`php artisan serve --port=8010`) and pass the same port in `API_BASE_URL` |

## 5. Reading the code

Start with [`docs/SPEC.md`](docs/SPEC.md), then the rule
(`backend/app/Services/EmployeeService.php`), then the mobile state machine
(`mobile/lib/features/employees/bloc/`). Layer diagrams, the full data flow
and the decision log are in [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md);
the 15-question guided tour for reviewers is in
[`docs/INTERVIEW_NOTES.md`](docs/INTERVIEW_NOTES.md).
