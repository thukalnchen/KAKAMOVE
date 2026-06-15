# 🌐 Multi-Language Support Guide

## Tổng quan

Tính năng đa ngôn ngữ cho phép người dùng chuyển đổi giữa:
- 🇻🇳 **Tiếng Việt** (mặc định)
- 🇺🇸 **English**

## Cấu trúc files

```
lalamove_app/
├── lib/
│   ├── l10n/
│   │   ├── app_localizations.dart     # Manual localization class
│   │   ├── app_vi.arb                 # Tiếng Việt (backup)
│   │   └── app_en.arb                 # English (backup)
│   ├── providers/
│   │   └── language_provider.dart     # Quản lý ngôn ngữ
│   └── screens/
│       └── common/
│           └── language_settings_screen.dart  # UI chọn ngôn ngữ
```

## Cách chạy

### Bước 1: Cài đặt dependencies

```bash
cd lalamove_app
flutter pub get
```

### Bước 2: Chạy app

```bash
flutter run
```

## Cách sử dụng trong code

### 1. Import

```dart
import 'package:lalamove_app/l10n/app_localizations.dart';
```

### 2. Sử dụng text đa ngôn ngữ

```dart
// Trong widget:
final l10n = AppLocalizations.of(context)!;

Text(l10n.login)
Text(l10n.myOrders)
Text(l10n.deliveryAddress)

// Với placeholder:
Text(AppLocalizations.of(context)!.hello('Khang'))  // "Xin chào, Khang!"

// Với số lượng (plural):
Text(AppLocalizations.of(context)!.orderCount(5))  // "5 đơn hàng"
```

### 3. Thay đổi ngôn ngữ

```dart
// Toggle ngôn ngữ
context.read<LanguageProvider>().toggleLanguage();

// Set ngôn ngữ cụ thể
context.read<LanguageProvider>().setLanguage('en');
context.read<LanguageProvider>().setLanguage('vi');
```

### 4. Kiểm tra ngôn ngữ hiện tại

```dart
final provider = context.watch<LanguageProvider>();

// Kiểm tra
if (provider.isVietnamese) {
  // Đang dùng tiếng Việt
}

// Lấy thông tin
print(provider.currentLanguageName);  // "Tiếng Việt" hoặc "English"
print(provider.currentLanguageFlag);  // "🇻🇳" hoặc "🇺🇸"
```

## Thêm ngôn ngữ mới

### 1. Tạo file ARB mới

Ví dụ thêm tiếng Nhật: `lib/l10n/app_ja.arb`

```json
{
  "@@locale": "ja",
  "appName": "Lalamove",
  "login": "ログイン",
  "register": "登録",
  ...
}
```

### 2. Cập nhật language_provider.dart

```dart
static const List<Locale> supportedLocales = [
  Locale('vi'),
  Locale('en'),
  Locale('ja'),  // Thêm mới
];

static const Map<String, String> languageNames = {
  'vi': 'Tiếng Việt',
  'en': 'English',
  'ja': '日本語',  // Thêm mới
};

static const Map<String, String> languageFlags = {
  'vi': '🇻🇳',
  'en': '🇺🇸',
  'ja': '🇯🇵',  // Thêm mới
};
```

### 3. Chạy gen-l10n

```bash
flutter gen-l10n
```

## Các text đã được dịch

| Key | Tiếng Việt | English |
|-----|------------|---------|
| login | Đăng nhập | Login |
| register | Đăng ký | Register |
| logout | Đăng xuất | Logout |
| myOrders | Đơn hàng của tôi | My Orders |
| tracking | Theo dõi đơn hàng | Track Order |
| profile | Hồ sơ | Profile |
| settings | Cài đặt | Settings |
| language | Ngôn ngữ | Language |
| pending | Chờ xử lý | Pending |
| processing | Đang xử lý | Processing |
| shipped | Đang giao | Shipping |
| delivered | Đã giao | Delivered |
| cancelled | Đã hủy | Cancelled |
| ... | ... | ... |

## Widgets hỗ trợ

### LanguageQuickSelector

Widget hiển thị trong Settings:

```dart
import 'screens/common/language_settings_screen.dart';

// Trong settings screen:
LanguageQuickSelector()
```

### LanguageToggleButton

Nút toggle nhanh (dùng trong AppBar):

```dart
import 'screens/common/language_settings_screen.dart';

AppBar(
  actions: [
    LanguageToggleButton(showLabel: true),
  ],
)
```

## Troubleshooting

### Lỗi: "AppLocalizations not found"

```bash
# Chạy lại gen-l10n
flutter gen-l10n

# Restart IDE
# Hoặc chạy clean build
flutter clean
flutter pub get
flutter gen-l10n
```

### Lỗi: "Could not find a file named 'pubspec.yaml'"

Đảm bảo đang ở đúng thư mục `lalamove_app`:

```bash
cd DoAnCNPMNC/lalamove_app
flutter gen-l10n
```

### Ngôn ngữ không đổi

Kiểm tra đã wrap app trong `Consumer<LanguageProvider>` và truyền đúng `locale`:

```dart
Consumer<LanguageProvider>(
  builder: (context, languageProvider, child) {
    return MaterialApp(
      locale: languageProvider.locale,  // ← Quan trọng!
      ...
    );
  },
)
```

## Screenshots

```
┌─────────────────────────────────────┐
│          Chọn ngôn ngữ              │
├─────────────────────────────────────┤
│                                     │
│    🌐                               │
│    Ngôn ngữ                         │
│    Chọn ngôn ngữ                    │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ 🇻🇳  Tiếng Việt         ✓  │   │
│  └─────────────────────────────┘   │
│                                     │
│  ┌─────────────────────────────┐   │
│  │ 🇺🇸  English             ○  │   │
│  └─────────────────────────────┘   │
│                                     │
│  Ngôn ngữ sẽ được áp dụng cho      │
│  toàn bộ ứng dụng                   │
└─────────────────────────────────────┘
```
