# 🔔 Discord Webhook + QR Code Integration - Setup Guide

## 📋 Tính năng đã implement

✅ **QR Code Service** - Tạo mã QR cho đơn hàng  
✅ **Discord Webhook** - Gửi thông báo đơn hàng mới  
✅ **Auto notification** - Tự động gửi khi tạo đơn  
✅ **QR trong chi tiết** - Hiển thị QR để nhân viên quét  

---

## 🚀 BƯỚC 1: Cài đặt Discord Webhook

### 1.1. Tạo Discord Server (nếu chưa có)
1. Mở Discord Desktop/Web
2. Click dấu `+` bên trái → "Create My Own"
3. Đặt tên: `Lalamove Orders` hoặc tên bạn thích

### 1.2. Tạo Webhook URL
1. Vào server → Click chuột phải vào channel (ví dụ: #orders)
2. **Edit Channel** → **Integrations** → **Webhooks**
3. Click **Create Webhook** hoặc **New Webhook**
4. Đặt tên: `Lalamove Bot`
5. Upload avatar (optional): https://cdn-icons-png.flaticon.com/512/3081/3081559.png
6. **Copy Webhook URL** (dạng: `https://discord.com/api/webhooks/...`)
7. Save Changes

### 1.3. Cấu hình Webhook trong Code

Mở file: `lib/services/discord_webhook_service.dart`

**Tìm dòng 8:**
```dart
static const String _webhookUrl = 'YOUR_DISCORD_WEBHOOK_URL_HERE';
```

**Thay bằng:**
```dart
static const String _webhookUrl = 'https://discord.com/api/webhooks/1234567890/abcdef...';
```

**QUAN TRỌNG**: Dán ĐÚNG webhook URL bạn vừa copy!

---

## 🧪 BƯỚC 2: Test Webhook

### Test 1: Chạy test webhook đơn giản

Thêm đoạn code này vào `main.dart` trong hàm `main()`:

```dart
import 'package:lalamove_app/services/discord_webhook_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Test Discord webhook
  print('🧪 Testing Discord webhook...');
  await DiscordWebhookService.testWebhook();
  
  runApp(const MyApp());
}
```

Chạy app và kiểm tra:
- Console: `✅ Discord notification sent successfully`
- Discord channel: Xuất hiện message "Test Notification"

---

## 📱 BƯỚC 3: Test Tạo Đơn Hàng

### 3.1. Cài packages mới
```bash
cd DoAnCNPMNC/lalamove_app
flutter pub get
```

### 3.2. Tạo đơn hàng test
1. **Login** vào app với tài khoản customer
2. **Tạo đơn hàng mới**:
   - Tên người gửi: "Test Store"
   - Thêm 2-3 kiện hàng
   - Địa chỉ giao: "123 Nguyễn Huệ, Q1"
   - SĐT: 0912345678
3. **Click "Tạo đơn hàng"**

### 3.3. Kiểm tra kết quả

**✅ Trong Console:**
```
📤 Sending Discord notification for order #123...
✅ Discord notification sent for order #123
```

**✅ Trong Discord Channel:**
Sẽ xuất hiện message như này:

```
🆕 ĐƠN HÀNG MỚI #123
━━━━━━━━━━━━━━━━━━━━━
👤 Khách hàng: Test Store
📱 Số điện thoại: 0912345678
📦 Số kiện hàng: 3 kiện
💰 Tổng tiền: 165,000đ
📍 Địa chỉ giao hàng: 123 Nguyễn Huệ, Q1

[Hình ảnh QR Code]

Lalamove Delivery System
```

**✅ Trong Chi tiết đơn hàng:**
- Mở đơn hàng vừa tạo
- Scroll xuống phần "Mã QR đơn hàng"
- Thấy QR code với text "Mã đơn hàng: #123"

---

## 🎯 Cách Sử Dụng

### Quy trình hoàn chỉnh:

```
1. Khách hàng tạo đơn hàng trong app
           ↓
2. App tự động gửi thông báo → Discord channel
           ↓
3. Nhân viên nhận thông báo real-time
           ↓
4. Khách hàng mở chi tiết đơn → Thấy QR code
           ↓
5. Nhân viên kho quét QR để xác nhận nhận hàng
```

---

## 🔧 Tùy Chỉnh

### Bật/Tắt Discord notifications

File: `lib/services/discord_webhook_service.dart`

```dart
// Dòng 11: Đổi true → false để tắt
static const bool _enabled = false;  // Tắt notifications
```

### Thay đổi avatar bot

```dart
// Dòng 140-141
'avatar_url': 'https://your-custom-image-url.png',
```

### Thay đổi màu sắc embed

```dart
// Dòng 17-21: Màu theo status
static const int _colorNew = 0x3498db;      // Blue
static const int _colorPending = 0xf39c12;  // Orange
static const int _colorCompleted = 0x2ecc71; // Green
```

---

## 📊 Format QR Code

**QR Data Format:**
```
ORDER:{orderId}:{timestamp}
Ví dụ: ORDER:123:1700000000000
```

**Parse QR Code:**
```dart
final orderId = QrService.parseOrderQrData(scannedData);
if (orderId != null) {
  print('Order ID: $orderId');
}
```

---

## ⚠️ Troubleshooting

### Lỗi: "Discord webhook URL not configured"
**Nguyên nhân**: Chưa thay webhook URL  
**Giải pháp**: Xem lại BƯỚC 1.3

### Lỗi: "Discord webhook failed: 404"
**Nguyên nhân**: Webhook URL sai hoặc đã bị xóa  
**Giải pháp**: Tạo webhook mới và cập nhật URL

### Lỗi: "Failed to send Discord notification"
**Nguyên nhân**: Không có internet hoặc Discord API down  
**Giải pháp**: Kiểm tra kết nối internet, retry sau

### QR code không hiển thị
**Nguyên nhân**: Order ID null  
**Giải pháp**: Đảm bảo `order['id']` tồn tại

---

## 🎉 Kết Luận

Bạn đã setup thành công:
- ✅ Discord webhook integration
- ✅ QR code generation
- ✅ Auto notification on order creation
- ✅ QR display in order details

**Next steps (Optional):**
- [ ] Thêm notification cho status updates
- [ ] Implement QR scanner cho staff app
- [ ] Thêm email notifications
- [ ] Analytics cho notification metrics

---

**Cần trợ giúp?** Comment trong code hoặc check logs trong console! 🚀
