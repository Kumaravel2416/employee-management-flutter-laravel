# Architecture

How the Employee Management assessment is put together: repository layout,
the two applications, their internal layers, and one end-to-end data flow.

## Repository layout

```
employee-management/
  backend/                  Laravel 13 API (PHP 8.4, SQLite)
  mobile/                   Flutter app (Flutter 3.41, Dart 3.11)
  docs/                     SPEC, ARCHITECTURE, API, TEST_SCENARIOS, INTERVIEW_NOTES
  README.md                 setup, run and test instructions
  .gitignore                ignores .env, vendor/, build/, etc.
```

## Backend layers (Laravel 13)

Request flow top to bottom; each layer has exactly one job.

```
HTTP request
  │
  ▼
routes/api.php                       GET /api/v1/employees (the only route)
  │                                   middleware: throttle:api → auth.api_key → security_headers
  ▼
app/Http/Middleware/
  • ThrottleRequests (Laravel)        rate limiting, 429 with the error envelope
  • EnsureValidApiKey                 timing-safe X-API-Key check, 401 when missing/wrong
  • SecurityHeaders                   nosniff, DENY, no-referrer, no-store
  ▼
app/Http/Controllers/Api/V1/EmployeeController
  │                                   thin: one method, delegates to the service,
  ▼                                   wraps the result in the resource + envelope
app/Services/EmployeeService
  │                                   THE 5-year rule lives here and nowhere else
  ▼
app/Models/Employee + app/Http/Resources/EmployeeResource
                                      dumb mapper: 10 whitelisted fields, nothing else
```

- `app/Support/ApiEnvelope.php` builds every success and error body, so the
  response shape is guaranteed identical across controller, middleware and the
  exception renderer.
- `config/api.php` holds the rate limit and CORS allow-list; `config/app.php`
  reads `APP_TIMEZONE` (set to `Asia/Kolkata` in `.env`).
- `bootstrap/app.php` registers the route group, middleware aliases and a JSON
  exception renderer so even 404/500 keep the documented envelope.

## Mobile layers (Flutter, MVVM with Bloc)

```
View                ViewModel                 Model
────                ─────────                ─────
EmployeeListScreen  EmployeeBloc             EmployeeRepository
 widgets/ (card,    EmployeeFilterCubit      EmployeeApiService
 summary, search,   ThemeCubit               Employee, EmployeeSummary,
 chips, sort,                                EmployeeFilter, EmployeeSortOption
 details, empty)

Screen ──► Bloc/Cubit ──► Repository ──► API service (Dio) ──► Laravel controller
```

- **View** (`features/employees/views`, `features/employees/widgets`,
  `core/widgets`) renders state and forwards user intents as events. It never
  imports Dio or the repository.
- **ViewModel** (`bloc/`, `cubit/`, `core/theme/cubit/`) owns behaviour:
  `EmployeeBloc` for the data lifecycle, `EmployeeFilterCubit` for
  search/filter/sort, `ThemeCubit` for light/dark.
- **Model** (`models/`, `repositories/`, `services/`) parses and serves data.
  `EmployeeRepository` is the seam the bloc depends on (and the seam tests mock).
- `core/` holds cross-cutting concerns: config (`--dart-define` values),
  network (Dio factory, API-key interceptor, endpoints, timeouts), typed
  errors with a Dio mapper, the Material 3 design system (colours as a
  `ThemeExtension`, 8px spacing grid, radii, Inter typography, soft shadows),
  responsive breakpoints and shared widgets.
- `injection.dart` (get_it) wires everything: a configured Dio singleton,
  lazy service/repository singletons, a ThemeCubit singleton, and factories for
  the per-screen bloc/cubit.

### State machines

`EmployeeBloc` (events → states):

```
EmployeeLoadRequested    ─► EmployeeLoading ─► EmployeeLoaded / EmployeeEmpty / EmployeeError
EmployeeRetryRequested   ─► EmployeeLoading ─► … (same terminal states)
EmployeeRefreshRequested ─► (no loading state: content stays on screen)
                                └─► EmployeeLoaded / EmployeeEmpty / EmployeeError
```

`EmployeeLoaded`/`EmployeeEmpty` carry a `syncedAt` timestamp so every fetch
emits a distinct state — bloc skips equal states, and without this a
pull-to-refresh of unchanged data would never complete its future.

`EmployeeFilterState.applyTo(list)` is a pure function (status filter →
search → sort), unit-tested without any widget.

## End-to-end data flow (one screen load)

1. `main()` disables google_fonts runtime fetching (Inter ships as assets),
   registers dependencies in `getIt`, runs `EmployeeManagementApp`.
2. `EmployeeListScreen` creates `EmployeeBloc` from `getIt` and immediately
   adds `EmployeeLoadRequested`.
3. The bloc emits `EmployeeLoading`; the screen shows the shimmer skeleton
   matching the final grid shape.
4. The bloc calls `EmployeeRepository.fetchEmployees()` →
   `EmployeeApiService.fetchEmployees()` → Dio GET `/api/v1/employees`.
5. `ApiKeyInterceptor` (from `core/network/interceptors/`) adds the
   `X-API-Key` header built from `--dart-define=API_KEY`.
6. Laravel middleware chain: rate limit → API-key check → security headers.
7. `EmployeeController` asks `EmployeeService` for all employees. The service
   computes `is_highlighted` (active AND joined strictly before today−5y) and
   `years_of_service`, and decorates each model.
8. `EmployeeResource` maps each employee to the 10 documented fields;
   `ApiEnvelope` wraps them as `{success, message, data, meta}`.
9. Back in Dart, the service validates the envelope, parses `data` into
   `Employee` models (throwing `ParseException` on any contract drift), and the
   bloc emits `EmployeeLoaded(employees, syncedAt)`.
10. The screen renders summary cards (computed client-side from the list),
    search, chips, sort menu and the responsive grid. Highlighted cards read
    their green tokens from the `AppColors` theme extension.
11. A pull-to-refresh sends `EmployeeRefreshRequested`; the same chain runs
    without a loading state so the list never blanks out.

## Design decisions worth knowing

| Decision | Why |
|---|---|
| Rule in one backend service | one source of truth; Flutter can never disagree with the server |
| `meta` carries only `total` | the four summary counts are derived client-side from one list |
| `syncedAt` in loaded/empty states | guarantees distinct bloc emissions so refresh futures complete |
| `AppColors` as `ThemeExtension` | theme-aware semantic tokens; zero hard-coded colours in widgets |
| Dio behind a repository | bloc tests mock one seam; the API can gain caching without UI changes |
| Plain HTTP blocked in release | `createApiClient` throws unless the base URL is https in release builds |
| Inter bundled as assets + fetching disabled | offline-safe, deterministic in tests, no font flash |

See `docs/SPEC.md` for requirements-level detail and `docs/API.md` for the
wire contract.
