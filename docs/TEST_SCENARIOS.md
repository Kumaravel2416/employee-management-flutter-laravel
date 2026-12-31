# Test Scenarios

Every row below maps a scenario to the automated test that covers it, with the
**actual status from the last real run**. Nothing is claimed without a run.

Last run (this machine, 2026-12-31):

- Backend: `php artisan test --compact` → **21 passed, 68 assertions**
- Mobile: `flutter test` → **112 passed** (`flutter analyze` → no issues)
- Live smoke test: `php artisan serve --port=8010` + curl → envelopes,
  boundary rows and security headers verified against the running server

## Backend scenarios

| ID | Scenario | Steps | Expected result | Automated test | Actual status |
|---|---|---|---|---|---|
| B-01 | 4 completed years, active | Freeze today at 2026-06-15; employee joined 2022-06-15, active | Not highlighted, `years_of_service` 4 | `test_highlight_rule_returns_expected_result` ("four completed years is not highlighted") | Pass |
| B-02 | Exactly 5 years today, active | Joined 2021-06-15, active | NOT highlighted (rule is strictly more than 5), years 5 | `test_highlight_rule_returns_expected_result` ("exactly five years today is not highlighted") | Pass |
| B-03 | 5 years + 1 day, active | Joined 2021-06-14, active | Highlighted, years 5 | `test_highlight_rule_returns_expected_result` ("five years and one day is highlighted") | Pass |
| B-04 | 6 completed years, active | Joined 2020-06-15, active | Highlighted, years 6 | `test_highlight_rule_returns_expected_result` ("six completed years is highlighted") | Pass |
| B-05 | Under one year | Joined 2026-03-15, active | Not highlighted, years 0 | `test_highlight_rule_returns_expected_result` ("less than a year reports zero completed years") | Pass |
| B-06 | Inactive with 8 years | Joined 2018-06-15, inactive | NOT highlighted despite tenure, years 8 | `test_highlight_rule_returns_expected_result` ("inactive with eight completed years is not highlighted") | Pass |
| B-07 | Cutoff date math | Read the service's cutoff | Cutoff is exactly `today − 5 years` | `test_highlight_cutoff_date_is_five_years_before_today` | Pass |
| B-08 | Leap-day joiner, 28 Feb | Freeze 2025-02-28; joined 2020-02-29 | Not highlighted (4 completed years, no overflow) | `test_leap_day_joiner_is_not_highlighted_on_28_february_2025` | Pass |
| B-09 | Leap-day joiner, 1 Mar | Freeze 2025-03-01; joined 2020-02-29 | Highlighted (5 completed years) | `test_leap_day_joiner_is_highlighted_on_1_march_2025` | Pass |
| B-10 | Leap-day today edge | Freeze 2025-03-01; joined 2020-03-02 (1 day short of 5y) | Not highlighted | `test_joiner_one_day_short_of_five_years_on_leap_day_today_is_highlighted` | Pass |
| B-11 | Success envelope + flags | Migrate+seed, GET with valid key | 200, `{success, message, data[20], meta.total}`, flags computed | `test_lists_employees_with_the_success_envelope_and_computed_flags` | Pass |
| B-12 | API key missing | GET without `X-API-Key` | 401, "API key is missing. Send it in the X-API-Key header." | `test_returns_401_when_api_key_is_missing` | Pass |
| B-13 | API key wrong | GET with a bogus key | 401, "API key is invalid." | `test_returns_401_when_api_key_is_wrong` | Pass |
| B-14 | Empty table | Migrate without seeding, GET | 200, `data: []`, `meta.total: 0` | `test_returns_empty_data_when_table_has_no_employees` | Pass |
| B-15 | Rate limit exceeded | Limit set to 2; call 3 times | Third call 429 with error envelope | `test_returns_429_when_rate_limit_is_exceeded` | Pass |
| B-16 | Security headers | GET with valid key | nosniff / DENY / no-referrer / no-store present | `test_applies_security_headers_to_api_responses` | Pass |
| B-17 | Unknown API path | GET `/api/v1/unknown` | 404 in the JSON envelope | `test_returns_404_in_json_envelope_for_unknown_api_path` | Pass |
| B-18 | Non-GET method | POST to the endpoint | 405, read-only message | `test_returns_405_when_method_is_not_get` | Pass |

## Mobile scenarios

| ID | Scenario | Steps | Expected result | Automated test | Actual status |
|---|---|---|---|---|---|
| M-01 | Model parses payload | `Employee.fromJson` on full JSON | All 10 fields parsed, date typed | `employee_model_test.dart` — "parses a complete API payload" | Pass |
| M-02 | Model rejects bad payloads | Missing field / wrong types / bad date | `ParseException`, never broken UI | `employee_model_test.dart` — throws tests | Pass |
| M-03 | Initials and date formatting | Various names | "AS", single word "V", "?" for empty; "15 Jan 2020" | `employee_model_test.dart`, `app_date_formatter_test.dart` | Pass |
| M-04 | Summary counts | Derive from sample list | total 5 / active 4 / inactive 1 / highlighted 2 | `employee_summary_test.dart` | Pass |
| M-05 | API service success | Mock Dio 200 with envelope | Parsed employees list | `employee_api_service_test.dart` — success tests | Pass |
| M-06 | API service error mapping | Mock Dio 401 / timeout / bad envelope | `UnauthorizedException`, `NetworkException`, `ParseException`, `ServerException` | `employee_api_service_test.dart`, `exception_mapper_test.dart` (7 cases) | Pass |
| M-07 | Repository delegates | Mock service, call through | Same list; exceptions propagate typed | `employee_repository_test.dart` | Pass |
| M-08 | Bloc: load success | `EmployeeLoadRequested`, repo returns list | `[loading, loaded]` | `employee_bloc_test.dart` — "emits [loading, loaded]…" | Pass |
| M-09 | Bloc: load empty | Repo returns `[]` | `[loading, empty]` | `employee_bloc_test.dart` — "…empty…" | Pass |
| M-10 | Bloc: load failure | Repo throws `NetworkException` | `[loading, error]` with its message | `employee_bloc_test.dart` — "…error…" | Pass |
| M-11 | Bloc: unexpected exception | Repo throws `FormatException` | `[loading, error]` with safe message | `employee_bloc_test.dart` — "…unexpected exception…" | Pass |
| M-12 | Bloc: retry after error | Seed error, retry with success | `[loading, loaded]` | `employee_bloc_test.dart` — "…retrying after an error…" | Pass |
| M-13 | Bloc: refresh keeps content | Seed loaded, refresh | No loading state; new loaded state only | `employee_bloc_test.dart` — "…keeps content…" | Pass |
| M-14 | Bloc: distinct emissions | Refresh identical data | New `syncedAt` → state emitted (spinner completes) | `employee_bloc_test.dart` — "…distinct loaded state…" | Pass |
| M-15 | Filter cubit behaviour | Query/filter/sort/reset | Trimmed query, correct defaults, reset keeps sort | `employee_filter_cubit_test.dart` (6 cases) | Pass |
| M-16 | Filter state pure function | `applyTo` with each filter/search/sort | Correct visible lists; input never mutated | `employee_filter_state_test.dart` (17 cases) | Pass |
| M-17 | Theme cubit | Start → toggle ×2 | system → dark → light, distinct emissions | `theme_cubit_test.dart` | Pass |
| M-18 | Green highlight card | Render highlighted veteran | Green tint + border + "5+ Years" badge | `employee_card_test.dart` — "…green tint, border and badge" | Pass |
| M-19 | Exactly 5y not highlighted | Render boundary employee | No badge, no green tint | `employee_card_test.dart` — "exactly five completed years is NOT highlighted" | Pass |
| M-20 | Inactive veteran never green | Render inactive 8y employee | No badge, "Inactive" chip | `employee_card_test.dart` — "…inactive long-tenured…" | Pass |
| M-21 | Loading shimmer | Pump app with pending future | Skeleton shown, no cards, no exception | `employee_list_screen_test.dart` — "shows shimmer placeholders…" | Pass |
| M-22 | Loaded screen | Pump with sample list | 5 cards, summary 5/4/1/2, all names | `employee_list_screen_test.dart` — "shows the summary cards…" | Pass |
| M-23 | Highlight integration | Loaded screen | Card 1 tinted+badged; 5y-exact and inactive not | `employee_list_screen_test.dart` — "highlights long-serving…" | Pass |
| M-24 | Error view + Retry | Fail once, tap Retry | Error with message; retry reloads (2 fetches) | `employee_list_screen_test.dart` — "…recovers through Retry" | Pass |
| M-25 | Empty directory state | Empty list, tap Refresh | "No employees yet"; refresh populates | `employee_list_screen_test.dart` — "…directory is empty…" | Pass |
| M-26 | Search + no-match state | Type "aarav" then "does-not-exist" | 1 card; then "No matching employees" + Clear filters; clearing restores 5 | `employee_list_screen_test.dart` — "search narrows the list…" | Pass |
| M-27 | Search by dept/code | Type "finance" / "EMP-1005" | Matches department and employee code | `employee_list_screen_test.dart` — "search also matches…" | Pass |
| M-28 | Filter chips | Tap Highlighted/Inactive/Active/All | 2 / 1 / 4 / 5 cards | `employee_list_screen_test.dart` — "filter chips narrow…" | Pass |
| M-29 | Sort menu | Open menu, pick Name (Z–A) | Order reverses | `employee_list_screen_test.dart` — "sort menu reorders…" | Pass |
| M-30 | Pull-to-refresh | Fling grid down | Content stays, second fetch, no exception | `employee_list_screen_test.dart` — "pull-to-refresh keeps…" | Pass |
| M-31 | Theme toggle | Tap app-bar button | `themeMode` dark, icon flips | `employee_list_screen_test.dart` — "theme toggle…" | Pass |
| M-32 | Grid at 320px | Surface 320×668 | 1 column, no overflow | `employee_list_layout_test.dart` — "…one column at 320px…" | Pass |
| M-33 | Grid at tablet width | Surface 834×1112 | 2 columns, no overflow | `employee_list_layout_test.dart` — "…two columns…" | Pass |
| M-34 | Grid at desktop width | Surface 1366×900 | 3 columns, no overflow | `employee_list_layout_test.dart` — "…three columns…" | Pass |
| M-35 | Wide window + content cap | Surface 1920×1080 | 4 columns, grid centred at 1200px | `employee_list_layout_test.dart` — "…four columns and centres…" | Pass |
| M-36 | Details dialog (≥600px) | Tap card at 800×600 | AlertDialog with all fields; Close works | `employee_list_layout_test.dart` — "…dialog at 600px and wider" | Pass |
| M-37 | Details sheet (<600px) | Tap card at 400×800 | Bottom sheet; scrim tap dismisses | `employee_list_layout_test.dart` — "…bottom sheet below 600px" | Pass |
| M-38 | 1.5× text at 320px | textScale 1.5, 320×668 | No overflow, cards render | `employee_list_layout_test.dart` — "…320px with 1.5x text scale" | Pass |
| M-39 | 1.5× text at tablet | textScale 1.5, 834×1112 | No overflow, 2 columns | `employee_list_layout_test.dart` — "…tablet width with 1.5x…" | Pass |
| M-40 | Breakpoint math | Pure width → class/columns | 1/2/3/4 columns, sheet-vs-dialog, cap | `breakpoints_test.dart`, `employee_grid_layout_test.dart` | Pass |

## Manual checks

These are verified by the automated equivalents above; they were **not**
repeated on a physical handset in this environment (no device attached during
the assessment run). Steps are listed so a reviewer can confirm in a minute.

| ID | Check | Steps | Expected result | Automated equivalent | Manual status |
|---|---|---|---|---|---|
| MC-1 | Server down | Stop Laravel (`Ctrl-C`), launch the app | Error view with "No internet connection…", Retry appears; start server, tap Retry, list loads | M-24 (same code path, `NetworkException` from connection failure) | Not re-run manually — covered by M-24 |
| MC-2 | No network | Enable airplane mode on the device with the app running | Same error view; pull-to-refresh also lands on the error state | M-24, M-30 | Not re-run manually — covered by M-24 |
| MC-3 | Search with no results | Type `zzzz` in the search field | "No matching employees" + Clear filters button; tapping it restores the full list and clears the field | M-26 | Not re-run manually — covered by M-26 |
| MC-4 | Dark mode | Tap the moon icon in the app bar | Whole app switches to the dark theme, green highlight stays readable; toggle back | M-31 (mode switch), M-18/M-23 (green tokens per theme via `AppColors`) | Not re-run manually — covered by M-31 |
| MC-5 | Boundary rows in UI | Run backend with seed; open the app on Dec 31 | Karthik Menon green with badge; Divya Krishnan plain | Live curl verified the API rows (2026-12-31); UI badge logic M-19/M-23 | API verified live; UI verified via widget tests |

## Re-running everything

```bash
# backend
cd backend && php artisan test --compact && vendor/bin/pint --dirty

# mobile
cd mobile && flutter analyze && flutter test
```
