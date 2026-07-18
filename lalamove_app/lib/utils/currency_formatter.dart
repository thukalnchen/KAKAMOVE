/// Định dạng tiền VNĐ đúng chuẩn: chữ "đ" đứng trước, dùng "." ngăn cách
/// hàng nghìn (ví dụ 117712 -> "đ117.712", 12345 -> "đ12.345").
String formatVnd(num amount) {
  final rounded = amount.round();
  final isNegative = rounded < 0;
  final digits = rounded.abs().toString();

  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }

  return '${isNegative ? '-' : ''}đ${buffer.toString()}';
}

/// Giống [formatVnd] nhưng thêm dấu "+" phía trước khi [amount] dương và
/// [showPlus] được bật (dùng cho các dòng phụ phí/dịch vụ thêm).
String formatVndSigned(num amount, {bool showPlus = false}) {
  if (showPlus && amount > 0) {
    return '+${formatVnd(amount)}';
  }
  return formatVnd(amount);
}
