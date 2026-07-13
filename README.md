# Kharjam (خرجم)

A fully offline Android daily expense tracker with a local SQLite database (Drift).

## Features

- Quick expense entry with amount, category, Jalali (Persian) date, and optional note
- Transaction list with current-month summary
- Reports with pie and line charts
- Category management (default + custom categories)
- Persian RTL user interface
- Local storage on device (no internet required)

## Tech Stack

- Flutter + Material 3
- Drift (SQLite)
- Riverpod
- go_router
- fl_chart
- shamsi_date + persian_datetime_picker

## Run on Android

```bash
cd Expense-Diary
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### Build APK for device install

**Prerequisite:** Android SDK (Android Studio → SDK Manager)

```powershell
cd Expense-Diary
powershell -ExecutionPolicy Bypass -File tool\build_android.ps1
```

Output file:
`build\app\outputs\flutter-apk\app-release.apk`

**Install on phone:**
1. Transfer the APK to your phone (Telegram, USB, etc.)
2. Tap the file and choose Install
3. If you see an "unknown source" warning: Settings → Security → Allow unknown apps

**Install via USB (optional):**
- Enable USB Debugging in Developer Options on your phone
- `adb install build\app\outputs\flutter-apk\app-release.apk`

## Run on Chrome (Web)

```powershell
cd Expense-Diary
powershell -ExecutionPolicy Bypass -File tool/setup_web.ps1
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --no-web-resources-cdn
```

**Important:** The `--no-web-resources-cdn` flag is required because CanvasKit and Material fonts are downloaded from `gstatic.com` by default, which is often blocked in Iran.

For a production web build:

```bash
flutter build web --no-web-resources-cdn
```

If Chrome is not listed: run `flutter devices`, then `flutter run -d chrome --no-web-resources-cdn`

**Note:** Web data is stored in the browser's IndexedDB (separate from the Android database).

## Project Structure

Clean Architecture, feature-first layout:

```
lib/
├── core/           # theme, colors, Jalali dates, errors
├── app/            # router and DI providers
├── features/       # expense, category, report, settings
└── shared/         # Drift database and shared widgets
```

## Routes

| Path | Screen |
|------|--------|
| `/home` | Home — expense list |
| `/report` | Reports and charts |
| `/settings` | Settings hub |
| `/categories` | Category management |
| `/about` | About the app |
| `/add-expense` | Add expense (modal) |

## Database

Data is stored in `kharjam.sqlite` inside the app's documents folder.
On first launch, default categories and sample expenses are seeded.

## Developer

- **Saeed Abbasi** — [GitHub](https://github.com/saeedabbasi5080/Expense-Diary)
- Contact: saeed.abasi5080@gmail.com

## License

This project is open source. See the repository for details.
