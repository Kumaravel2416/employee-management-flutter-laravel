# SPEC.md — Employee Management (Laravel API + Flutter App)

> Specification-driven design document. This file is the **single source of truth** for scope,
> contracts and acceptance criteria. It was written **before** implementation (see README § Workflow).
> Anything not decided here is decided under [Assumptions](#13-assumptions).

| Field | Value |
|---|---|
| Product | Employee Management — read-only employee directory |
| Backend | PHP / Laravel API (latest stable), SQLite |
| Mobile | Flutter (stable channel), Dart |
| Timezone | Asia/Kolkata (single application timezone) |
| Version | 1.0.0 |
| Status | Implemented |

---

## 1. Overview

A small, production-quality **Employee Management** assessment application:

- A **Laravel API** serves all employee data from a seeded SQLite database.
- A **Flutter app** lists the employees with search, filters, sorting, summary cards,
  light/dark themes and a responsive layout.
- Employees who are **ACTIVE and have completed MORE THAN 5 years** of service are
  **highlighted in GREEN**.

The 5-year rule is computed **only on the backend** (single place, `EmployeeService`).
Flutter consumes the pre-computed `is_highlighted` flag and never re-implements the rule.

## 2. Scope

### 2.1 In scope
- One read-only endpoint: `GET /api/v1/employees` (list **all** employees).
- Employee list UI: summary cards, search, filter chips, sort menu, pull-to-refresh.
- GREEN highlight for active employees with > 5 completed years of service.
- Employee details (bottom sheet on compact screens, dialog on wide screens).
- Light and dark themes, responsive layout from phones to desktop widths.
- Automated tests: Laravel (unit + feature) and Flutter (unit + bloc + widget).

### 2.2 Out of scope (explicitly)
- Admin panel, login/authentication for users, add/edit/delete of employees.
- Pagination (all 20 seeded employees are returned in one response).
- Write endpoints of any kind. The API exposes **only GET**.
- Real-time updates, push notifications, offline persistence/caching.

## 3. Functional requirements

| ID | Requirement |
|---|---|
| FR-1 | The app displays all employees returned by `GET /api/v1/employees`. |
| FR-2 | Employees with `is_highlighted = true` render with a green tint, green border and a “5+ Years” badge, readable in light and dark themes. |
| FR-3 | Summary cards show Total, Active, Inactive and 5+ Years counts, computed from the loaded list. |
| FR-4 | The user can search by name, designation, department or employee code (case-insensitive). |
| FR-5 | The user can filter: All, Highlighted, Active, Inactive. |
| FR-6 | The user can sort: Name A–Z, Name Z–A, Longest service, Oldest joiner, Newest joiner. |
| FR-7 | The user can pull to refresh; the list reloads from the API. |
| FR-8 | On load failure the app shows an error view with a working Retry button. |
| FR-9 | Tapping an employee opens details: bottom sheet below 600 px, dialog at 600 px and above. |
| FR-10 | The user can toggle light/dark theme; the default follows the platform setting. |
| FR-11 | All employee data in the app comes from the API. Nothing is hard-coded. |

## 4. Data model

### 4.1 `employees` table (SQLite)

| Column | Type | Constraints | Notes |
|---|---|---|---|
| `id` | INTEGER | PK, auto-increment | |
| `employee_code` | VARCHAR(20) | UNIQUE, NOT NULL | Human code, e.g. `EMP-1001` |
| `name` | VARCHAR | NOT NULL | Full name |
| `email` | VARCHAR | UNIQUE, NOT NULL | Work email |
| `designation` | VARCHAR | NOT NULL | Job title |
| `department` | VARCHAR | NOT NULL | Team name |
| `joining_date` | DATE | NOT NULL | `Y-m-d`, assumed not in the future |
| `is_active` | BOOLEAN | NOT NULL, default true | Employment status |
| `created_at` / `updated_at` | TIMESTAMP | NOT NULL | Eloquent timestamps |

Computed (not stored) fields, produced by `EmployeeService` for every employee:

| Field | Type | Meaning |
|---|---|---|
| `years_of_service` | int | Completed **whole** years since `joining_date`, as of today in Asia/Kolkata |
| `is_highlighted` | bool | `is_active AND joining_date < (today − 5 years)` |

### 4.2 Seed data (20 employees, dates relative to today)

| Bucket | Count | Example relative tenure |
|---|---|---|
| Active, > 5 years (highlighted) | 8 | 5y+1d, 6y, 7y3m, 8y, 10y, 12y, 15y, leap-day 2020-02-29 |
| Active, exactly 5 years today (NOT highlighted) | 1 | 5y0d |
| Active, < 5 years (not highlighted) | 6 | 3m, 1y, 2y, 4y, 4y11m, 2y |
| Inactive, > 5 years (NOT highlighted) | 3 | 6y2m, 9y, 12y |
| Inactive, < 5 years (not highlighted) | 2 | 1y6m, 3y |

Totals: 15 active, 5 inactive, 8 highlighted. Boundary rows (5y exact, 5y+1d, leap day)
guarantee the business rule is visible in the demo data.

## 5. Business rules

### 5.1 The 5-year highlight rule

```
is_highlighted = is_active AND joining_date < cutoff_date
cutoff_date    = today(Asia/Kolkata) − 5 years      (strictly less than)
```

- Implemented in exactly **one** backend place: `app/Services/EmployeeService.php`.
- `isEligibleForHighlight()` and `calculateYearsOfService()` are the only business-rule functions;
  the controller, resource and seeder never repeat the rule.

### 5.2 Boundary behaviour (frozen “today” = 2026-06-15, Asia/Kolkata)

| joining_date | is_active | years_of_service | is_highlighted | Why |
|---|---|---|---|---|
| 2022-06-15 | yes | 4 | no | Only 4 completed years |
| 2021-06-16 | yes | 5 | **yes** | 5 years + 1 day completed |
| 2021-06-15 | yes | 5 | **no** | Exactly 5 years today → NOT more than 5 |
| 2018-06-15 | **no** | 8 | **no** | Great tenure, but inactive |
| 2020-02-29 (leap) | yes | 6 (on 2026-06-15) | yes | See 5.3 |

### 5.3 29 February (leap day)

The cutoff is always computed **from today backwards** (`today − 5 years`), never by
adding 5 years to a joining date, so a Feb-29 joining date can never overflow. For a
leap-day joiner (e.g. 2020-02-29):

| Frozen today | years_of_service | is_highlighted | Note |
|---|---|---|---|
| 2025-02-28 | 4 | no | 5th anniversary not reached yet |
| 2025-03-01 | 5 | yes | 5 whole years + 1 day completed |

`years_of_service` uses calendar `diff(...)->y` (completed whole years), which stays
consistent with the highlight rule on every boundary above.

### 5.4 Timezone

All “today” computations use **Asia/Kolkata** (`APP_TIMEZONE`). `years_of_service` and
`is_highlighted` therefore change at midnight IST regardless of server hardware clock.

## 6. API contract

### 6.1 Endpoint

| | |
|---|---|
| Method | `GET` (read-only; the only exposed method) |
| Path | `/api/v1/employees` |
| Auth | `X-API-Key` header, required, compared timing-safely (`hash_equals`) |
| Rate limit | 60 requests / minute / API key (429 beyond) |
| CORS | Only origins listed in `CORS_ALLOWED_ORIGINS` (mobile apps are not subject to CORS; this is defense in depth) |

### 6.2 Success response — `200 OK`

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
      "years_of_service": 9
    }
  ],
  "meta": { "total": 20 }
}
```

`data` is empty (`[]`) and `meta.total` is `0` when the table has no rows.
The resource exposes **only** the fields above — no timestamps, no internals.

### 6.3 Error responses — `{ "success": false, "message": "..." }`

| Status | When |
|---|---|
| 401 | `X-API-Key` missing → “API key is missing.” / wrong → “API key is invalid.” |
| 404 | Unknown API path |
| 405 | Non-GET method on the endpoint |
| 429 | Rate limit exceeded → “Too many requests. Please slow down.” |
| 500 | Unexpected server error → generic message; **never** a stack trace |

All errors share the same envelope; production guidance keeps `APP_DEBUG=false`.

## 7. UI states (Flutter)

| State | Rendering |
|---|---|
| Initial/Loading | Shimmer placeholder grid (summary + cards) |
| Loaded | Summary cards, search, chips, sort, responsive employee grid |
| Loaded, zero matches after search/filter | Empty-search state with “Clear filters” action |
| Empty (API returned 0 employees) | Empty state “There are no employees yet.” |
| Error | Error view (icon + message) with Retry → re-triggers load |
| Refresh (pull) | Native spinner; current content stays visible; result replaces list |

## 8. Responsive layout

| Window width | Layout |
|---|---|
| < 600 px (compact) | 1 card column; details as bottom sheet; 2×2 summary grid |
| 600–1024 px (medium) | 2 card columns; details as dialog |
| > 1024 px (expanded) | 3 columns (4 above 1440 px); content centred, max width 1200 px |

No visual overflow at 320 px logical width or with 1.5× text scale.

## 9. Non-functional requirements

- **Security**: read-only GET; API key via middleware; rate limiting; CORS allow-list;
  security headers (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`,
  `Cache-Control: no-store`); `.env` never committed; HTTPS required in production
  (plain HTTP is only permitted in debug builds, enforced in Dart and in the Android debug manifest).
  Honest limitation: an API key shipped inside a mobile binary can be extracted; real
  production needs user authentication (e.g. Laravel Sanctum).
- **Testability**: the clock is frozen in backend tests (`Carbon::setTestNow`) so rule
  results never change with time; Flutter data is injected via mocked repositories.
- **Quality gates**: `php artisan test` green, `./vendor/bin/pint` clean, `flutter analyze`
  clean, `flutter test` green.
- **Readability**: doc comments on every class/function; API calls documented with method,
  endpoint, request, response, errors and the call chain; no magic values; no dead code.

## 10. Acceptance criteria

| ID | Criterion | Verified by |
|---|---|---|
| AC-1 | All employees from the API are displayed | Feature test + widget test |
| AC-2 | Active > 5-year employees are green-highlighted with a “5+ Years” badge | Rule unit tests + widget test |
| AC-3 | Exactly-5-years (today) is NOT highlighted; 5y+1d IS | Unit tests `exactly_five_years…`, `five_years_plus_one_day…` |
| AC-4 | Inactive long-tenure employees are NOT highlighted | Unit test `inactive_employee…` |
| AC-5 | Feb-29 joiners handled without overflow | Unit tests `leap_day…` |
| AC-6 | `years_of_service` = completed whole years | Unit tests (0y, 4y, 5y, 8y) |
| AC-7 | Rule exists in exactly one place (`EmployeeService`) | Code review (ARCHITECTURE.md § Layers) |
| AC-8 | API success/error envelopes match §6 | Feature tests |
| AC-9 | Missing/wrong API key → 401 with error envelope | Feature tests |
| AC-10 | Empty table → success with `data: []`, `total: 0` | Feature test `empty table` |
| AC-11 | Flutter shows loading/empty/error(+retry)/loaded states | Widget tests |
| AC-12 | Search/filter/sort work purely client-side on loaded data | Cubit unit tests |
| AC-13 | Layout: 1/2/3 columns at 320/834/1366 px, no overflow at 1.5× text | Layout widget tests |
| AC-14 | Details: bottom sheet < 600 px, dialog ≥ 600 px | Widget test |
| AC-15 | Light and dark themes both readable (green highlight included) | Widget test + manual |
| AC-16 | No hard-coded employee data in the app | Code review |
| AC-17 | No add/edit/delete endpoints or UI | Code review + route list |

## 11. Edge cases

| # | Case | Behaviour |
|---|---|---|
| E-1 | Exactly 5 years on today’s date | Not highlighted (strict `<`) |
| E-2 | Joining on Feb 29 | Anniversary treated as Mar 1 of non-leap years; no overflow |
| E-3 | Joined less than 1 year ago | `years_of_service = 0`, not highlighted |
| E-4 | API key missing/wrong | 401 error envelope; app shows error view with retry |
| E-5 | Server down / no network | Dio maps to `NetworkException`; friendly error view with retry |
| E-6 | Empty database | Success `data: []`; app shows empty state |
| E-7 | Rate limit exceeded | 429 envelope; app shows retryable error |
| E-8 | Search with no results | Client-side empty-search state + Clear filters button |
| E-9 | Very long names/designations | Ellipsis + flexible layout; no overflow at 1.5× text scale |
| E-10 | Pull-to-refresh while data on screen | Content stays until new data arrives; spinner completes |

## 12. Traceability

| Requirement | Automated test (file) |
|---|---|
| FR-1 / AC-1 | `backend/tests/Feature/EmployeeApiTest.php`, `mobile/test/features/employees/views/employee_list_screen_test.dart` |
| FR-2 / AC-2 | `backend/tests/Unit/EmployeeServiceTest.php`, mobile card/screen widget tests |
| FR-3 | `mobile/test/features/employees/models/employee_summary_test.dart`, screen widget test |
| FR-4/5/6 / AC-12 | `mobile/test/features/employees/cubit/employee_filter_cubit_test.dart` |
| FR-7 / AC-11 | `mobile/test/features/employees/bloc/employee_bloc_test.dart` (refresh), widget tests |
| FR-8 / AC-11 | `employee_bloc_test.dart` (error → retry), screen widget tests |
| FR-9 / AC-14 | `mobile/test/features/employees/views/employee_list_layout_test.dart` (detail surface group) |
| FR-10 | `mobile/test/core/theme/cubit/theme_cubit_test.dart` |
| AC-3/4/5/6 | `backend/tests/Unit/EmployeeServiceTest.php` |
| AC-8/9/10 | `backend/tests/Feature/EmployeeApiTest.php` |
| AC-13 | `mobile/test/features/employees/views/employee_list_layout_test.dart` |

Full scenario matrix with actual statuses: `docs/TEST_SCENARIOS.md`.

## 13. Assumptions

1. **No pagination** — 20 seeded employees fit comfortably in one response; the contract keeps
   `meta` extensible so pagination can be added without breaking clients.
2. **Summary counts are computed in Flutter** from the loaded list (single client-side source of
   truth) instead of being duplicated in `meta`.
3. **“5+ Years”** is the UI label for the rule *more than 5 completed years*; the badge only
   ever appears on highlighted cards (≥ 6 whole years in practice, or 5y+1d..364d).
4. **Leap-day seed row uses fixed 2020-02-29** — Feb 29 only exists in leap years, so it cannot
   be expressed relative to an arbitrary “today”. All other seed dates are relative to today.
5. **Joining dates are never in the future**; the seeder guarantees it.
6. **The leap-day “5th anniversary” is Mar 1** in non-leap years (matching PHP/Carbon calendar
   arithmetic), documented in §5.3.
7. **No search debounce** — filtering is in-memory and cheap; each keystroke applies instantly.
8. **Theme default is the platform setting**; the first toggle switches to the explicit opposite
   mode and further taps alternate light/dark.
9. **Refresh keeps current content on screen** and swaps it when the response arrives; if the
   fetch fails, the error view replaces the list (Retry restores it). A `syncedAt` timestamp in
   the loaded/empty states guarantees every fetch emits a distinct state.
10. **API key ships in the binary via `--dart-define`** for this assessment; docs state plainly
    that it can be extracted and what production would use instead (Sanctum).
11. **CORS allow-list defaults empty** because the only intended client is a mobile app, which
    is not subject to CORS; the config exists for defense in depth / future web clients.
12. **Fonts are bundled** with the app (google_fonts assets, runtime fetching disabled) so the
    UI works fully offline and tests are deterministic.

## 14. Change log

| Version | Date | Change |
|---|---|---|
| 1.0.0 | 2026-12-31 | Initial specification, written before implementation |
