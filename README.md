# BMOS Mobile - Hệ Thống Quản Lý Kho Vật Liệu Thông Minh

## 📱 Giới Thiệu Dự Án

**BMOS Mobile** là một ứng dụng mobile được phát triển bằng **Flutter** nhằm cung cấp giao diện di động cho hệ thống quản lý kho vật liệu thông minh (**Building Material Operating System - BMOS**). Ứng dụng cho phép quản lý tài khoản người dùng, giám sát trạng thái kho, quản lý điều khiển các thiết bị ngoại vi thông qua giao tiếp **Socket.IO** với máy chủ backend.

### 🎯 Mục Đích Chính

- Cung cấp giao diện quản lý trên thiết bị di động
- Kết nối real-time với máy chủ BMOS thông qua WebSocket
- Quản lý tài khoản người dùng với hệ thống phân quyền bậc
- Giám sát trạng thái các tế bào lưu trữ (cell) trong kho
- Điều khiển các thiết bị relay thông minh

---

## 🏗️ Kiến Trúc Ứng Dụng

### Cấu Trúc Thư Mục

```
lib/
├── main.dart                          # Điểm khởi động ứng dụng
├── config/
│   └── constants.dart                 # Cấu hình máy chủ và API endpoints
└── screens/
    ├── login.dart                     # Màn hình đăng nhập
    ├── admin/                         # Các tab quản lý Admin
    │   ├── dashboard.dart             # Dashboard chính (Tab controller)
    │   ├── account_list_tab.dart      # Tab danh sách tài khoản
    │   ├── account_form_tab.dart      # Tab thêm/sửa tài khoản
    │   ├── monitor_tab.dart           # Tab giám sát kho
    │   └── control_tab.dart           # Tab điều khiển thiết bị
    └── monitor/                       # Dành cho loại người dùng Monitor (đang phát triển)

test/
└── widget_test.dart                   # Unit test cho widgets

android/, ios/, macos/, linux/, windows/
                                        # Cấu hình native cho các nền tảng
```

### Sơ Đồ Luồng Ứng Dụng

```
┌─────────────┐
│  main.dart  │
└──────┬──────┘
       │
       ▼
┌──────────────────┐
│ BMOSApp (Material) │
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│ LoginScreen      │
│ (HTTP Request)   │
└──────┬───────────┘
       │ ✓ Đăng nhập thành công
       │
       ├─ Admin Role
       │    └──► AdminDashboard
       │         ├── AccountList (Danh sách tài khoản)
       │         ├── AccountForm (Thêm/Sửa tài khoản)
       │         ├── MonitorTab  (Giám sát kho)
       │         └── ControlTab  (Điều khiển relay)
       │
       └─ Monitor Role
            └──► Monitor Screen (đang phát triển)
```

---

## 🔧 Công Nghệ & Dependencies

### Ngôn Ngữ & Framework

- **Dart 3.9.2+**: Ngôn ngữ lập trình chính
- **Flutter**: Framework UI multi-platform (Web, Android, iOS, macOS, Linux, Windows)
- **Material Design 3**: Thiết kế UI theo Material spec

### Dependencies Chính

| Package            | Phiên Bản | Mục Đích                                |
| ------------------ | --------- | --------------------------------------- |
| `flutter`          | SDK       | Framework UI                            |
| `cupertino_icons`  | ^1.0.8    | Icon theo style iOS                     |
| `socket_io_client` | ^3.1.4    | Kết nối WebSocket real-time với máy chủ |
| `http`             | ^1.6.0    | HTTP client cho API requests            |

### Dev Dependencies

- `flutter_test`: Unit testing
- `flutter_lints`: Lint rules cho code quality

### Yêu Cầu Hệ Thống

- **SDK Dart/Flutter**: ^3.9.2
- **Minimum API Level (Android)**: 21+
- **Minimum iOS Version**: 11.0+

---

## 📋 Cấu Hình & Constants

### File: `lib/config/constants.dart`

Chứa các hằng số cấu hình máy chủ:

```dart
const String SERVER_IP = '14.241.169.17';      // IP máy chủ BMOS
const String SOCKET_PORT = '1111';             // Port Socket.IO
const String SOCKET_URL = 'http://$SERVER_IP:$SOCKET_PORT';
const String API_LOGIN = 'http://$SERVER_IP:$SOCKET_PORT/api/login';
```

**Chỉ dẫn sửa cấu hình:**

- Để dùng máy chủ cục bộ: Thay `SERVER_IP = '14.241.169.17'` bằng `'192.168.x.x'` hoặc `'localhost'`
- Kiểm tra port Socket.IO trên máy chủ backend (mặc định: 1111)

---

## 🚀 Chuẩn Bị & Chạy Ứng Dụng

### 1. Cài Đặt Môi Trường

#### Trên Windows

```bash
# Cài đặt Flutter SDK (nếu chưa có)
# Download từ https://flutter.dev/docs/get-started/install/windows

# Verify cài đặt
flutter doctor

# Cài đặt dependencies
flutter pub get
```

#### Trên macOS

```bash
# Cài đặt Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# Verify
flutter doctor

# Cài đặt dependencies
flutter pub get
```

### 2. Chạy Ứng Dụng

```bash
# Run trên thiết bị Android kết nối
flutter run -d android

# Run trên iOS simulator
flutter run -d ios

# Run trên Chrome (Web)
flutter run -d chrome

# Run với chế độ Release (tối ưu hiệu năng)
flutter run --release

# Run với chế độ Debug (debug info, hot reload)
flutter run -d <device_id>
```

### 3. Build APK/App Bundle

```bash
# Build APK Android
flutter build apk --release

# Build App Bundle (Google Play)
flutter build appbundle --release

# Build iOS App
flutter build ios --release

# Build Web
flutter build web --release
```

---

## 👥 Hệ Thống Phân Quyền (Role-based Access)

Ứng dụng sử dụng hệ thống phân quyền bậc:

| Rol        | Rank | Mô Tả              | Quyền Hạn                         |
| ---------- | ---- | ------------------ | --------------------------------- |
| `admin`    | 1    | Admin cấp cao nhất | Toàn quyền hệ thống               |
| `admin1`   | 2    | Admin cấp 2        | Quản lý tài khoản, giám sát       |
| `admin2`   | 3    | Admin cấp 3        | Giám sát, điều khiển              |
| `monitor1` | 4    | Monitor cấp 1      | Chỉ xem dữ liệu                   |
| `monitor2` | 5    | Monitor cấp 2      | Chỉ xem dữ liệu (đang phát triển) |

**Logic:**

- Role có `rank` thấp hơn có quyền cao hơn
- Người dùng chỉ có thể quản lý tài khoản có rank ≥ rank của mình
- Dữ liệu hiển thị phụ thuộc vào role

---

## 🔐 Quy Trình Đăng Nhập

### 1. **LoginScreen** (`lib/screens/login.dart`)

**Chức năng:**

- Yêu cầu nhập username và password
- Gửi HTTP POST request đến `/api/login`
- Xử lý response từ máy chủ
- Điều hướng dựa vào role

**API Request:**

```
POST /api/login
Content-Type: application/json

{
  "user": "username",
  "pass": "password"
}
```

**Response Format:**

```json
{
  "success": true,
  "role": "admin",
  "user": {
    "id": 1,
    "name": "Tên Admin",
    "role": "admin"
  }
}
```

**Xử lý Lỗi:**

- Nếu `success == false`: Hiển thị lỗi từ `msg`
- Nếu HTTP error: Hiển thị mã lỗi
- Nếu timeout: Thông báo không kết nối được server
- Nếu role không phải admin: Thông báo tính năng đang phát triển

**Timeout:** 8 giây

---

## 📊 Admin Dashboard - Các Tính Năng Chính

### `AdminDashboard` (`lib/screens/admin/dashboard.dart`)

**Cấu Trúc:** Tab-based UI với 4 tab chính:

#### **Tab 1: Account List** (`account_list_tab.dart`)

**Chức năng:**

- Hiển thị danh sách tất cả tài khoản người dùng
- Phân loại tài khoản theo role với màu sắc khác nhau
- Xem chi tiết thông tin tài khoản (ID, Username, Role, Email, etc.)
- Sửa thông tin tài khoản (nếu có quyền)
- Xóa tài khoản (nếu có quyền)

**Hiển thị:**

```
┌─────────────────────────────┐
│ Username: admin1            │ (Red: admin, Orange: admin1, etc.)
│ 📧 Email: admin@example.com │
│ 👤 Role: admin1             │
│ 📅 Created: 2024-01-15      │
│ ✏️ [Sửa]  🗑️ [Xóa]          │
└─────────────────────────────┘
```

**Permission Check:** Role của user phải có rank < rank của account cần sửa/xóa

#### **Tab 2: Account Form** (`account_form_tab.dart`)

**Chức năng:**

- Thêm tài khoản mới
- Sửa thông tin tài khoản hiện có
- Validate input trước khi submit
- Hiển thị form động dựa vào role được phép

**Fields:**

- Username (required, unique)
- Password (required, minimum 6 characters)
- Email (required, email format)
- Role (dropdown, phụ thuộc vào quyền của admin)
- Full Name (optional)

#### **Tab 3: Monitor Tab** (`monitor_tab.dart`)

**Chức năng:**

- Hiển thị trạng thái real-time của 7 khối kho (Pack 1-7)
- Mỗi khối có 16 tế bào lưu trữ (Cell 1-16)
- Cập nhật thời gian ghi vào từng tế bào

**Data Structure:**

```dart
Map<int, List<Map<String, dynamic>>> packsData = {
  1: [
    {'cell_id': 1, 'time': '14:30:45'},
    {'cell_id': 2, 'time': '14:35:12'},
    ...
    {'cell_id': 16, 'time': '--:--:--'},
  ],
  2: [...],
  ...
  7: [...]
};
```

**Giao Diện:**

```
┌──────────────────────────────────┐
│ PACK 1: Cell | Time              │
│ ┌─────────────────────────────┐ │
│ │ Cell 1  │  14:30:45         │ │
│ │ Cell 2  │  14:35:12         │ │
│ │ Cell 3  │  --:--:--         │ │
│ │ ...                         │ │
│ │ Cell 16 │  12:15:30         │ │
│ └─────────────────────────────┘ │
└──────────────────────────────────┘
```

**Cập nhật dữ liệu:** Nhận từ Socket.IO events từ máy chủ

#### **Tab 4: Control Tab** (`control_tab.dart`)

**Chức năng:**

- Điều khiển các relay ngoại vi
- Bật/tắt relay (On/Off)
- Hiển thị trạng thái relay hiện tại
- Gửi command qua Socket.IO đến máy chủ

**Giao Diện:**

```
┌────────────────────┐
│ RELAY CONTROL      │
├────────────────────┤
│ Relay 1: ⚪ OFF   │
│ Relay 2: 🟢 ON    │
│ Relay 3: ⚪ OFF   │
│ [Toggle Button]    │
└────────────────────┘
```

---

## 🔌 Socket.IO Real-time Communication

### Kết Nối Socket.IO

**Khởi tạo trong `dashboard.dart`:**

```dart
late IO.Socket socket;

void _initSocket() {
  socket = IO.io(SOCKET_URL, <String, dynamic>{
    'transports': ['websocket'],
    'autoConnect': true,
  });

  socket.on('connect', (_) {
    setState(() => isConnected = true);
  });

  socket.on('disconnect', (_) {
    setState(() => isConnected = false);
  });

  socket.on('server_time', (data) {
    setState(() => serverTime = data['time']);
  });

  socket.on('pack_update', (data) {
    // Cập nhật dữ liệu pack từ máy chủ
    int packId = data['pack_id'];
    packsData[packId] = List.from(data['cells']);
  });
}
```

### Các Event Socket.IO Dự Kiến

| Event            | Hướng           | Dữ Liệu                          | Mô Tả                         |
| ---------------- | --------------- | -------------------------------- | ----------------------------- |
| `connect`        | Server → Client | -                                | Khi client kết nối thành công |
| `disconnect`     | Server → Client | -                                | Khi kết nối bị ngắt           |
| `server_time`    | Server → Client | `{'time': 'HH:MM:SS'}`           | Thời gian máy chủ             |
| `pack_update`    | Server → Client | `{'pack_id': 1, 'cells': [...]}` | Cập nhật trạng thái pack      |
| `relay_status`   | Server → Client | `{'relay': 1, 'status': 'on'}`   | Trạng thái relay              |
| `send_relay_cmd` | Client → Server | `{'relay': 1, 'cmd': 'on'}`      | Điều khiển relay              |

---

## 🎨 Giao Diện & Styling

### Theme Configuration

**Main App Theme** (`main.dart`):

```dart
theme: ThemeData(
  primarySwatch: Colors.blue,
  visualDensity: VisualDensity.adaptivePlatformDensity,
  scaffoldBackgroundColor: Colors.grey[100],
),
```

### Material Design

- Sử dụng Material Icons cho tất cả icons
- Colors: Blue (primary), Red/Orange/Amber (role colors), Grey (backgrounds)
- ScaffoldBackgroundColor: Xám nhạt `Colors.grey[100]`

### Responsive Design

- Sử dụng `VisualDensity.adaptivePlatformDensity` để thích ứng với các thiết bị khác nhau
- Layouts sử dụng `Row`, `Column`, `Expanded` để responsive

---

## 🐛 Xử Lý Lỗi & Exception

### HTTP Request Error Handling

```dart
try {
  final response = await http.post(...)
    .timeout(const Duration(seconds: 8));

  if (response.statusCode == 200) {
    // Xử lý thành công
  } else {
    // Lỗi HTTP status
  }
} catch (e) {
  // Network error, timeout, etc.
}
```

### SnackBar Notifications

- Lỗi: `backgroundColor: Colors.redAccent`
- Thành công: `backgroundColor: Colors.green`
- Info: `backgroundColor: Colors.blueAccent`

### Mounted Check

Luôn kiểm tra `if (!mounted) return;` trước khi gọi `setState()` sau async operations để tránh "setState() called after dispose()"

---

## 📦 Phát Triển & Bảo Trì

### Cấu Trúc Code

1. **Naming Convention:**
   - Classes: `PascalCase` (e.g., `LoginScreen`, `AdminDashboard`)
   - Functions/Methods: `camelCase` (e.g., `handleLogin()`, `_initSocket()`)
   - Constants: `SCREAMING_SNAKE_CASE` (e.g., `SOCKET_URL`, `ROLE_RANK`)
   - Private members: prefix `_` (e.g., `_userController`, `_handleLogin()`)

2. **Code Organization:**
   - Import statements đặt ở đầu file
   - Constants đặt sau imports
   - Widget build() cuối cùng
   - Helper methods ở giữa

3. **Comments:**
   - File comments: `// lib/screens/login.dart`
   - Method comments: Giải thích logic phức tạp
   - Inline comments: Cho những đoạn khó hiểu

### Linting & Code Quality

```bash
# Kiểm tra linting errors
flutter analyze

# Fix linting issues tự động
dart fix --apply

# Format code
dart format lib/

# Run tests
flutter test
```

### Hot Reload & Development

```bash
# Hot reload (reload code mà không restart app)
# Trong terminal sau khi chạy 'flutter run': nhấn 'r'

# Hot restart (restart app mà giữ trạng thái)
# Nhấn 'R'

# Full app restart
# Nhấn 'q' rồi chạy lại 'flutter run'
```

---

## 📱 Platform-Specific Configuration

### Android (`android/`)

- `build.gradle.kts`: Cấu hình build, dependencies
- `local.properties`: SDK location (tự động sinh)
- `app/src/main/AndroidManifest.xml`: App permissions
- Compile API: 34+
- Min SDK: 21+

### iOS (`ios/`)

- `Runner.xcworkspace`: Workspace chính (open thay vì .xcodeproj)
- `Podfile`: Dependency management cho CocoaPods
- `Runner/Info.plist`: App configuration
- Min iOS Version: 11.0+

### Web (`web/`)

- `index.html`: HTML entry point
- `manifest.json`: PWA configuration
- `main.dart.js`: Compiled Dart code

### Windows/macOS/Linux

- CMake build configuration
- Platform-specific Flutter embedding

---

## 🔄 State Management

### Hiện Tại: `setState()`

Ứng dụng sử dụng `StatefulWidget` với `setState()` cơ bản.

**Nâng cấp trong tương lai:**

- **Provider**: State management đơn giản hơn
- **Riverpod**: Modern state management
- **GetX**: State + Routing + Dependencies
- **BLoC**: Complex state management

---

## 🚨 Các Tính Năng Đang Phát Triển

1. **Monitor Screen** (`lib/screens/monitor/`)
   - Chỉ hiển thị dữ liệu (không sửa)
   - Phù hợp cho người dùng giám sát (monitor role)
   - Giao diện read-only

2. **Offline Mode**
   - Lưu cache dữ liệu local
   - Sync khi online

3. **Notifications**
   - Push notifications
   - In-app alerts

4. **Analytics**
   - Tracking user behavior
   - Reports generation

5. **i18n (Internationalization)**
   - Hỗ trợ đa ngôn ngữ
   - Hiện tại: Tiếng Việt

---

## 📚 Tài Liệu Tham Khảo

- [Flutter Documentation](https://flutter.dev/docs)
- [Dart Language Tour](https://dart.dev/guides/language/language-tour)
- [Socket.IO Flutter Client](https://pub.dev/packages/socket_io_client)
- [HTTP Package](https://pub.dev/packages/http)
- [Material Design 3](https://m3.material.io/)

---

## 🤝 Hướng Dẫn Tiếp Tục Phát Triển

### Để AI khác (hoặc bạn) tiếp tục:

1. **Hiểu cấu trúc:**
   - Đọc `lib/main.dart` trước
   - Sau đó `lib/screens/login.dart`
   - Rồi `lib/screens/admin/dashboard.dart`

2. **Chạy ứng dụng:**

   ```bash
   flutter pub get
   flutter run
   ```

3. **Thêm tính năng mới:**
   - Tạo file `.dart` mới trong `lib/screens/`
   - Import vào `dashboard.dart` hoặc file cha thích hợp
   - Thêm tab mới nếu cần

4. **Sửa cấu hình máy chủ:**
   - Chỉnh `lib/config/constants.dart`
   - `flutter run` lại

5. **Xử lý Socket.IO events:**
   - Thêm listeners trong `_initSocket()` method
   - Xử lý data và gọi `setState()`

6. **Debug:**
   ```bash
   # Xem log console
   flutter run -v  # Verbose mode
   ```

---

## 📞 Liên Hệ & Hỗ Trợ

- **Project Name:** BMOS Mobile
- **Framework:** Flutter
- **Language:** Dart 3.9.2+
- **Min Platform:** Android 21+, iOS 11.0+
- **Status:** In Development (v1.0.0)

---

**Generated:** 2024 | **Last Updated:** 2026

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
