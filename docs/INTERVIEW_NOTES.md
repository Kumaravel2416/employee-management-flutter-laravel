# Interview Notes

A guided tour of the assessment: the architecture, the interesting decisions,
and 15 questions a reviewer is likely to ask, with honest answers.

## The one-sentence summary

A read-only Laravel 13 API computes a 5-year-service highlight rule in a
single service and serves 20 seeded employees to a Flutter app built with
MVVM (Bloc + Cubit), which renders them as a responsive Material 3 grid with
green-highlighted veterans, search, filters, sorting, dark mode and full
offline/error handling.

## MVVM in this project

- **Model** — `Employee`, `EmployeeSummary`, `EmployeeFilter`,
  `EmployeeSortOption`, `EmployeeRepository`, `EmployeeApiService`. Data and
  data access only.
- **ViewModel** — `EmployeeBloc` (data lifecycle: load/refresh/retry),
  `EmployeeFilterCubit` (search/filter/sort state), `ThemeCubit` (light/dark).
  They hold state and translate user intent into repository calls. No widgets,
  no Dio.
- **View** — `EmployeeListScreen` and the widgets under
  `features/employees/widgets`. They render state and dispatch events. They
  never call the API and never import Dio.

The dependency direction is strictly View → ViewModel → Model, wired through
`get_it` in `injection.dart`.

## Bloc vs Cubit — why both

A **Bloc** is events + states: the data lifecycle has three distinct user
intents (initial load, pull-to-refresh, retry) whose handling differs (refresh
skips the loading state), so explicit event classes document each intent and
make the transition table testable.

A **Cubit** is just methods + state: the filter (search, filter, sort) and
theme toggles are simple "set a value" operations — event classes would add
ceremony without information. Using the lighter tool where it fits is the
point, not dogma.

## The 5-year rule

```
is_highlighted = is_active AND joining_date < today(Asia/Kolkata) − 5 years
```

- Lives in **one** place: `backend/app/Services/EmployeeService.php`. The
  Flutter app only reads the flag — client and server can never disagree.
- Exactly 5 years today → NOT highlighted (strict `<`); 5 years + 1 day →
  highlighted.
- Leap days: joining 2020-02-29 gives 4 completed years on 2025-02-28 and 5 on
  2025-03-01 (Carbon's overflow semantics are business-correct here; the test
  matrix freezes the clock and proves both).
- `years_of_service` = completed whole years, computed in the same service.

## Security choices

1. **Read-only surface** — one GET route; writes don't exist, and other
   methods get 405 from middleware before touching the database.
2. **API key** — `X-API-Key`, timing-safe comparison, distinct 401 messages
   for missing vs wrong keys.
3. **Rate limiting** — 60 req/min per IP (configurable), 429 in the error
   envelope.
4. **CORS allow-list** — only configured origins.
5. **Security headers** — nosniff, DENY, no-referrer, no-store.
6. **`.env` never committed**; `.env.example` documents every variable;
   `APP_DEBUG=false` guidance in the README; JSON exception renderer keeps
   404/500 stack traces inside the envelope.
7. **Honest limitation**: any key shipped inside an APK/IPA can be extracted.
   This key gates casual abuse; real production needs per-user auth such as
   Laravel Sanctum. Release builds additionally ship with
   `--obfuscate --split-debug-info` and refuse plain-HTTP base URLs.

## 15 likely questions

**1. Why compute the highlight flag on the server instead of in Flutter?**
One source of truth. If the rule lived in two places, a timezone or
calendar bug on one side would silently disagree with the other. The server
also owns the clock (Asia/Kolkata), which is the business's definition of
"today".

**2. How does the exactly-5-years boundary work?**
The cutoff is `today − 5 years`, and the comparison is strict: joining
strictly before the cutoff highlights. Someone whose 5th anniversary is today
has NOT completed more than 5 years, so they light up tomorrow. Both cases
are in the test matrix and in the seed data (Divya vs Karthik).

**3. What happens on 29 February?**
Carbon's date arithmetic treats 2020-02-29 − 5y as 2025-03-01 (overflow
forward), which matches "completed years" intuition. A leap-day joiner has
4 completed years on Feb 28 and 5 on Mar 1 — both frozen-clock tests prove
it, and the seeder includes a leap-day employee.

**4. Why does `EmployeeLoaded` carry a `syncedAt` timestamp?**
bloc skips emissions equal to the current state. After a pull-to-refresh that
returns identical data, the new state would be "equal" and never emitted, so
`RefreshIndicator.onRefresh`'s future would hang. The fresh `syncedAt` makes
every fetch distinct. (Found by reading bloc's `onEmit` source, not by
guessing.)

**5. Why a repository layer when it just delegates?**
It's the seam. The bloc depends on `EmployeeRepository`, tests mock that one
class, and when a real app adds caching, pagination or a second data source,
nothing above the seam changes. Delegation today is the cheapest price for
that option.

**6. How do you keep colours out of widget code?**
Material 3 handles the standard palette; the semantic extras (success greens,
shimmer pair) live in `AppColors`, a `ThemeExtension` with light and dark
palettes. Widgets read `Theme.of(context).extension<AppColors>()!` — the
green of the 5-year badge is the same token in both themes.

**7. How is the layout responsive without overflow?**
Column count comes from `Breakpoints.gridColumnsFor(width)` (1/2/3/4), card
height scales with the text scaler (`textScaler.scale(184)`), and every
variable-width row uses `Wrap` instead of `Row`. Tests pump the real screen at
320px, 834px, 1366px and 1920px and at 1.5× text scale, asserting zero
layout exceptions.

**8. Bottom sheet vs dialog — who decides?**
`Breakpoints.shouldUseDialog(width)` — sheet below 600px, dialog at 600px+.
The same `EmployeeDetailsContent` renders in both, so there's one details
implementation, not two.

**9. What does the error view actually show, and how does recovery work?**
Dio exceptions are mapped to a sealed `AppException` hierarchy
(network / unauthorized / rate-limit / server / parse), each with a
user-ready message. The bloc turns any failure into `EmployeeError(message)`;
the view shows it with a Retry button that dispatches `EmployeeRetryRequested`
— same path as the initial load. The widget test scripts fail-then-succeed
and asserts two repository calls.

**10. How is the app configured per environment?**
Everything comes from `--dart-define`: `API_BASE_URL` (default
`http://10.0.2.2:8000` for the Android emulator; `127.0.0.1` on the iOS
simulator) and `API_KEY`. `createApiClient` refuses a plain-HTTP base URL in
release builds; the Android debug manifest allows cleartext only for debug,
and iOS gets `NSAllowsLocalNetworking`. No secrets are Dart literals.

**11. Why Inter bundled as assets instead of runtime google_fonts?**
Determinism and offline safety: the UI can never wait on a font download,
fonts never differ between runs, and widget tests never touch the network
(`allowRuntimeFetching = false`, set in `main` and in the test config).

**12. What's in `meta`, and why so little?**
Only `{ total }`. The four summary numbers (Total/Active/Inactive/5+ Years)
are derived client-side from the single loaded list, so there's exactly one
list of truth in the client and no possibility of disagreeing counts.

**13. How do tests stay time-independent?**
Backend tests freeze Carbon with `travelTo` (the rule matrix runs against
2026-06-15 and separate leap-day cases against 2025 dates). Mobile tests use
hand-frozen fixture employees with fixed joining dates; no test reads the
wall clock.

**14. What did you actually run?**
Backend: `php artisan test --compact` → 21 passed, 68 assertions; Pint clean.
Mobile: `flutter analyze` → no issues; `flutter test` → 112 passed. Plus a
live smoke test: served the API on port 8010 and curl-verified the success
envelope, both 401s, 405, 404, rate limiting headers, security headers and
the boundary rows. A debug APK build was also compiled. What was NOT done:
running on a physical device/emulator by hand (no interactive device session
in this environment) — the manual checks are documented with steps in
`TEST_SCENARIOS.md`.

**15. What would you build next?**
Server-side pagination (`meta` already anticipates it), ETag/If-None-Match
caching, per-user auth with Sanctum replacing the shared key, an offline
cache behind the existing repository seam, and pagination-aware refresh.
None of it is in scope here — the assessment is deliberately complete and
small rather than half-finished and large.

## Reading order for a reviewer

1. `docs/SPEC.md` — the contract this code implements
2. `backend/app/Services/EmployeeService.php` — the rule, ~60 readable lines
3. `backend/tests/Unit/EmployeeServiceTest.php` — the boundary matrix
4. `mobile/lib/features/employees/bloc/` — the state machine
5. `mobile/lib/features/employees/views/employee_list_screen.dart` — how MVVM
   wires together
6. `mobile/test/features/employees/views/` — widget + layout tests
