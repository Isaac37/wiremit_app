# AI use

## 2026-12-16: Dashboard stuck on loading skeletons

- **AI did:** found the cause. `assets/mock/dashboard.json` didn't exist and wasn't registered in `pubspec.yaml`. Also, the missing asset throws a `FlutterError`, which `on Exception` in `DashboardController.refresh()` doesn't catch, so the screen stayed on skeletons instead of showing the error state.
- then I registered the asset in `pubspec.yaml`.

## 2026-12-16: Mock data generator

- **File:** `tool/generate_dashboard.dart`, which writes `assets/mock/dashboard.json`.
- **AI did:** wrote and ran the generator script (this one it wrote directly into the repo), using the brief's sample data (Rudo Moyo, USD 1,240.50, Wiremit Visa 4417, 08/29) and a fixed seed (`Random(4417)`), so the 1,000 activity items are the same on every run. It checked the output with the app's own DTO parser.
- **Why a generator, not hand-written JSON:** the brief asks for *seeded* items, and a script is reproducible and easy to change.



## 2026-12-16: Tests

- **Files:** `test/core/format_test.dart`, `test/core/validators_test.dart`, `test/domain/liveness_test.dart`, `test/helpers.dart`, `test/features/dashboard_screen_test.dart`, `test/features/activity_screen_test.dart`, `packages/wm_ui/test/status_chip_golden_test.dart`.
- **AI did:** helped with the creation of the test fiels


## 2026-12-16: CI

- **File:** `.github/workflows/ci.yml`.
- **AI did:** assisted with the creation of the ci.yml file.


## 2026-12-16: DevTools investigation

- **AI did:** translated the finding i got from the devtools , performance wise.
- **I did:** profiled on my phone, measured startup time (1,157 ms), applied each change and re-profiled, reverted both, took the three screenshots, and wrote up the result.






