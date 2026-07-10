# خرجم (Kharjam)

اپلیکیشن اندروید ثبت هزینه روزانه — کاملاً آفلاین با دیتابیس محلی SQLite (Drift).

## ویژگی‌ها

- ثبت سریع هزینه با مبلغ، دسته‌بندی، تاریخ شمسی و توضیحات
- لیست تراکنش‌ها با خلاصه ماه جاری
- گزارش با نمودار دایره‌ای و خطی
- مدیریت دسته‌بندی‌ها (پیش‌فرض + سفارشی)
- رابط کاربری فارسی RTL
- ذخیره‌سازی محلی روی گوشی (بدون نیاز به اینترنت)

## Tech Stack

- Flutter + Material 3
- Drift (SQLite)
- Riverpod
- go_router
- fl_chart
- shamsi_date + persian_datetime_picker

## اجرا روی اندروید

```bash
cd Expense-Diary
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

### ساخت APK برای نصب روی گوشی

**پیش‌نیاز:** Android SDK (از Android Studio → SDK Manager)

```powershell
cd Expense-Diary
powershell -ExecutionPolicy Bypass -File tool\build_android.ps1
```

فایل خروجی:
`build\app\outputs\flutter-apk\app-release.apk`

**نصب روی گوشی:**
1. فایل APK را به گوشی منتقل کنید (تلگرام، USB، ...)
2. روی فایل بزنید و «نصب» را بزنید
3. اگر خطای «منبع ناشناس» داد: Settings → Security → Allow unknown apps

**نصب با USB (اختیاری):**
- USB Debugging را در Developer Options گوشی فعال کنید
- `adb install build\app\outputs\flutter-apk\app-release.apk`

## اجرا روی Chrome (وب)

```powershell
cd Expense-Diary
powershell -ExecutionPolicy Bypass -File tool/setup_web.ps1
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --no-web-resources-cdn
```

**مهم:** فلگ `--no-web-resources-cdn` لازم است چون CanvasKit و فونت‌های Material به‌صورت پیش‌فرض از `gstatic.com` دانلود می‌شوند و در ایران معمولاً در دسترس نیستند.

برای build نهایی:

```bash
flutter build web --no-web-resources-cdn
```

اگر Chrome در لیست نبود: `flutter devices` و بعد `flutter run -d chrome --no-web-resources-cdn`

**نکته:** داده‌های وب در IndexedDB مرورگر ذخیره می‌شوند (جدا از دیتابیس اندروید).

## ساختار پروژه

معماری Clean Architecture به صورت Feature-First:

```
lib/
├── core/           # تم، رنگ‌ها، تاریخ شمسی، خطاها
├── app/            # Router و DI providers
├── features/       # expense, category, report
└── shared/         # دیتابیس Drift و ویجت‌های مشترک
```

## مسیرها

| مسیر | صفحه |
|------|------|
| `/home` | خانه — لیست هزینه‌ها |
| `/report` | گزارش و نمودارها |
| `/categories` | مدیریت دسته‌بندی |
| `/add-expense` | ثبت هزینه (مودال) |

## دیتابیس

داده‌ها در فایل `kharjam.sqlite` داخل پوشه documents اپ ذخیره می‌شوند.
در اولین اجرا، دسته‌بندی‌های پیش‌فرض و چند هزینه نمونه seed می‌شوند.
