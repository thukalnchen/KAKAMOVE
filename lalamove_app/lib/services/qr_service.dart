import 'package:qr_flutter/qr_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';

/// Service for generating QR codes for orders
/// Used by staff to scan and track order delivery
class QrService {
  /// Generate QR code data string for an order
  /// Format: ORDER:{orderId}:{timestamp}
  static String generateOrderQrData(int orderId) {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return 'ORDER:$orderId:$timestamp';
  }

  /// Parse QR code data to extract order ID
  /// Returns order ID if valid, null otherwise
  static int? parseOrderQrData(String qrData) {
    try {
      final parts = qrData.split(':');
      if (parts.length == 3 && parts[0] == 'ORDER') {
        return int.parse(parts[1]);
      }
    } catch (e) {
      print('❌ Error parsing QR data: $e');
    }
    return null;
  }

  /// Generate QR code widget for display
  static Widget generateQrWidget({
    required String data,
    double size = 200.0,
    Color backgroundColor = Colors.white,
    Color foregroundColor = Colors.black,
  }) {
    return QrImageView(
      data: data,
      version: QrVersions.auto,
      size: size,
      backgroundColor: backgroundColor,
      eyeStyle: QrEyeStyle(
        eyeShape: QrEyeShape.square,
        color: foregroundColor,
      ),
      dataModuleStyle: QrDataModuleStyle(
        dataModuleShape: QrDataModuleShape.square,
        color: foregroundColor,
      ),
      embeddedImage: null,
      embeddedImageStyle: null,
      errorCorrectionLevel: QrErrorCorrectLevel.H,
    );
  }

  /// Convert QR code widget to PNG image bytes
  /// Used for sending QR code to Discord/Email
  static Future<Uint8List?> generateQrImageBytes({
    required String data,
    double size = 400.0,
  }) async {
    try {
      final qrValidationResult = QrValidator.validate(
        data: data,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.H,
      );

      if (qrValidationResult.status != QrValidationStatus.valid) {
        print('❌ QR validation failed: ${qrValidationResult.error}');
        return null;
      }

      final qrCode = qrValidationResult.qrCode;
      final painter = QrPainter.withQr(
        qr: qrCode!,
        eyeStyle: const QrEyeStyle(
          eyeShape: QrEyeShape.square,
          color: Colors.black,
        ),
        dataModuleStyle: const QrDataModuleStyle(
          dataModuleShape: QrDataModuleShape.square,
          color: Colors.black,
        ),
        embeddedImageStyle: null,
        embeddedImage: null,
        color: Colors.black,
        emptyColor: Colors.white,
        gapless: true,
      );

      // Create image from painter
      final pictureRecorder = ui.PictureRecorder();
      final canvas = Canvas(pictureRecorder);
      
      // Draw white background
      final paint = Paint()..color = Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(0, 0, size, size),
        paint,
      );

      // Draw QR code
      painter.paint(canvas, Size(size, size));
      
      final picture = pictureRecorder.endRecording();
      final img = await picture.toImage(size.toInt(), size.toInt());
      final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
      
      return byteData?.buffer.asUint8List();
    } catch (e) {
      print('❌ Error generating QR image bytes: $e');
      return null;
    }
  }

  /// Generate QR code for order details display
  static Widget buildOrderQrWidget({
    required int orderId,
    double size = 200.0,
    bool showLabel = true,
    String? label,
    String? hint,
  }) {
    final qrData = generateOrderQrData(orderId);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: generateQrWidget(
            data: qrData,
            size: size,
          ),
        ),
        if (showLabel) ...[
          const SizedBox(height: 12),
          Text(
            label ?? 'Mã đơn hàng: #$orderId',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            hint ?? 'Nhân viên vui lòng quét để xác nhận',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
        ],
      ],
    );
  }

  /// Validate if QR data is a valid order QR code
  static bool isValidOrderQr(String qrData) {
    return parseOrderQrData(qrData) != null;
  }
}
