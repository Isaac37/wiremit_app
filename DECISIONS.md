# Decisions

A dated log of the choices behind this app. Dates and times come from the commit that put each decision into the code. The newest entries are at the bottom.

## 15 Dec 2026

### 09:50 Project setup (`10ca4ce`)
- Started from a standard Flutter app on Flutter 3.50.1 / Dart 3.14.0.

### 14:19 Component library in its own package (`f8fe26d`)
- The UI kit lives in `packages/wm_ui`, linked to the app through a pub workspace.
- **Why:** tokens and components stay separate from app logic, they can be tested on their own, and the gallery shows them in isolation.

### 15:51 Poppins as the typeface (`5637e96`)
- Downloaded Poppins and bundled it inside `wm_ui`, so the app and the gallery use the same font.
- **Why:** the font is bundled rather than fetched at runtime, so text looks the same offline and in golden tests.

## 16 Dec 2026

### 06:09 App structure, state and privacy (`5fecab7`)
- **Structure:** app folders grouped by layer: `core`, `data`, `domain`, `features`, `app`.
- **State management:** Provider with `ChangeNotifier`. Services are built once in `main()` and passed down.
  - **Why:** it's small and standard, and it's enough for a few screens with no shared streams.
- **Cold start:** settings, wallet status and identity status load before the first frame.
  - **Why:** the theme doesn't flicker from light to dark at launch.
- **Security and privacy:**
  - preferences and IDs are kept in `flutter_secure_storage`;
  - document photos are encrypted with AES-GCM (`cryptography`), with the key held in secure storage.
- **Backend:** repositories are mocks with realistic delays, behind the same interface a real API would use.
- **Debug switches:** these force failure states such as a dashboard error, card not eligible and a liveness fault, so every error screen can be reached on purpose.
- **Validation:**
  - documents must be JPG, PNG or PDF, up to 5 MB;
  - OTP codes are 6 digits, and `000000` is always rejected.

### 08:43 Generated mock data (`6bbe03f`)
- `assets/mock/dashboard.json` has 1,000 activity items, made by `tool/generate_dashboard.dart` with a fixed seed.
- **Why:** 1,000 rows tests list performance for real, and the fixed seed gives the same file on every run.
- The asset is registered in `pubspec.yaml`. Without it, the dashboard stayed on loading skeletons.

### 09:36 to 09:42 Unit tests (`81646ef`, `fb7f176`)
- Tests cover the formatters and validators.
- The liveness check is tested for pass, timeout and fail.
- **Why:** `LivenessSession.tick(dt)` takes time as input instead of reading a clock, so these tests run instantly and give the same result every time.

### 10:01 Widget tests (`58a642a`)
- **Dashboard:** the skeleton, then the content; hiding the balance; and the error state, then a retry.
- **Activity:** only the visible rows are built, fewer than 50 of the 1,000.
- **Approach:**
  - an in-memory store and a bundle that reads the JSON from disk, so no device plugins are needed;
  - `pump(duration)` instead of `pumpAndSettle`, because skeleton animations never settle.

### 10:28 Golden test (`ba78171`)
- Status chips are captured in light and dark.
- Real Poppins is loaded in the test, so the goldens show real text rather than placeholder boxes.

### 11:08 CI (`2a250df`)
- GitHub Actions runs `flutter analyze` and the tests for both the app and `wm_ui` on every push.
- **Why it runs on Windows:** the goldens were made on Windows, and font rendering differs between operating systems.
- Analyzer infos fail the build, so the warnings were fixed rather than ignored.
