import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

/// Service for sending notifications to Discord via webhooks
/// Sends order creation alerts with QR codes to Discord channel
class DiscordWebhookService {
  // Discord webhook URL - Configured and ready to use!
  // Get webhook from: Discord Server → Edit Channel → Integrations → Webhooks
  static const String _webhookUrl = 'https://discord.com/api/webhooks/1442900676475617292/dnEzdugIyfP2LMwNo0eKFXFp5RtNMMwI4cH0d1LbdK0i8mFJJMOL9HHXBSrlt02QiwsG';
  
  // Enable/disable Discord notifications
  static const bool _enabled = true;
  
  // Discord embed color codes
  static const int _colorNew = 0x3498db;      // Blue - New order
  static const int _colorPending = 0xf39c12;  // Orange - Pending
  static const int _colorInProgress = 0x9b59b6; // Purple - In progress
  static const int _colorCompleted = 0x2ecc71; // Green - Completed
  static const int _colorCancelled = 0xe74c3c; // Red - Cancelled

  /// Send order creation notification to Discord
  static Future<bool> sendOrderNotification({
    required int orderId,
    required String pickupAddress,
    required String customerPhone,
    required String deliveryAddress,
    required double totalAmount,
    required int itemCount,
    String? notes,
    Uint8List? qrImageBytes,
  }) async {
    if (!_enabled) {
      print('ℹ️ Discord notifications disabled');
      return false;
    }

    if (_webhookUrl == 'YOUR_DISCORD_WEBHOOK_URL_HERE') {
      print('⚠️ Discord webhook URL not configured');
      return false;
    }

    try {
      print('📤 Sending Discord notification for order #$orderId...');

      // Build embed message
      final embed = {
        'title': '🆕 ĐƠN HÀNG MỚI #$orderId',
        'description': '━━━━━━━━━━━━━━━━━━━━━',
        'color': _colorNew,
        'fields': [
          {
            'name': '📍 Địa chỉ nhận hàng',
            'value': deliveryAddress,
            'inline': false,
          },
          {
            'name': '📱 Số điện thoại',
            'value': customerPhone,
            'inline': true,
          },
          {
            'name': '📦 Số kiện hàng',
            'value': '$itemCount kiện',
            'inline': true,
          },
          {
            'name': '💰 Tổng tiền',
            'value': AppUtils.formatCurrency(totalAmount),
            'inline': true,
          },
          {
            'name': '📤 Địa chỉ gửi hàng',
            'value': pickupAddress,
            'inline': false,
          },
          if (notes != null && notes.isNotEmpty)
            {
              'name': '📝 Ghi chú',
              'value': notes,
              'inline': false,
            },
        ],
        'footer': {
          'text': 'Lalamove Delivery System',
        },
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      };

      // Send webhook with QR code if available
      if (qrImageBytes != null) {
        return await _sendWebhookWithImage(
          embed: embed,
          imageBytes: qrImageBytes,
          filename: 'order_$orderId.png',
        );
      } else {
        return await _sendWebhook(embed: embed);
      }
    } catch (e) {
      print('❌ Error sending Discord notification: $e');
      return false;
    }
  }

  /// Send order status update notification
  static Future<bool> sendOrderStatusUpdate({
    required int orderId,
    required String oldStatus,
    required String newStatus,
    String? updatedBy,
    String? notes,
  }) async {
    if (!_enabled || _webhookUrl == 'YOUR_DISCORD_WEBHOOK_URL_HERE') {
      return false;
    }

    try {
      final color = _getColorForStatus(newStatus);
      final emoji = _getEmojiForStatus(newStatus);

      final embed = {
        'title': '$emoji CẬP NHẬT ĐƠN HÀNG #$orderId',
        'description': '━━━━━━━━━━━━━━━━━━━━━',
        'color': color,
        'fields': [
          {
            'name': '📊 Trạng thái',
            'value': '~~$oldStatus~~ → **$newStatus**',
            'inline': false,
          },
          if (updatedBy != null)
            {
              'name': '👤 Cập nhật bởi',
              'value': updatedBy,
              'inline': true,
            },
          if (notes != null && notes.isNotEmpty)
            {
              'name': '📝 Ghi chú',
              'value': notes,
              'inline': false,
            },
        ],
        'footer': {
          'text': 'Lalamove Delivery System',
        },
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      };

      return await _sendWebhook(embed: embed);
    } catch (e) {
      print('❌ Error sending status update: $e');
      return false;
    }
  }

  /// Send webhook without image
  static Future<bool> _sendWebhook({required Map<String, dynamic> embed}) async {
    try {
      final response = await http.post(
        Uri.parse(_webhookUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'embeds': [embed],
          'username': 'Lalamove Bot',
          'avatar_url': 'https://cdn-icons-png.flaticon.com/512/3081/3081559.png',
        }),
      );

      if (response.statusCode == 204) {
        print('✅ Discord notification sent successfully');
        return true;
      } else {
        print('❌ Discord webhook failed: ${response.statusCode}');
        print('   Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Error sending webhook: $e');
      return false;
    }
  }

  /// Send webhook with image attachment (multipart/form-data)
  static Future<bool> _sendWebhookWithImage({
    required Map<String, dynamic> embed,
    required Uint8List imageBytes,
    required String filename,
  }) async {
    try {
      final uri = Uri.parse(_webhookUrl);
      final request = http.MultipartRequest('POST', uri);

      // Add embed as JSON payload
      final payload = json.encode({
        'embeds': [
          {
            ...embed,
            'image': {
              'url': 'attachment://$filename',
            },
          }
        ],
        'username': 'Lalamove Bot',
        'avatar_url': 'https://cdn-icons-png.flaticon.com/512/3081/3081559.png',
      });

      request.fields['payload_json'] = payload;

      // Add QR code image
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        imageBytes,
        filename: filename,
      ));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Discord notification with QR sent successfully');
        return true;
      } else {
        print('❌ Discord webhook failed: ${response.statusCode}');
        print('   Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Error sending webhook with image: $e');
      return false;
    }
  }

  /// Get Discord embed color based on order status
  static int _getColorForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return _colorPending;
      case 'confirmed':
      case 'picked_up':
      case 'in_transit':
        return _colorInProgress;
      case 'delivered':
      case 'completed':
        return _colorCompleted;
      case 'cancelled':
        return _colorCancelled;
      default:
        return _colorNew;
    }
  }

  /// Get emoji for order status
  static String _getEmojiForStatus(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return '⏳';
      case 'confirmed':
        return '✅';
      case 'picked_up':
        return '📦';
      case 'in_transit':
        return '🚚';
      case 'delivered':
      case 'completed':
        return '🎉';
      case 'cancelled':
        return '❌';
      default:
        return '📋';
    }
  }

  /// Test webhook connection
  static Future<bool> testWebhook() async {
    if (_webhookUrl == 'YOUR_DISCORD_WEBHOOK_URL_HERE') {
      print('⚠️ Discord webhook URL not configured');
      return false;
    }

    try {
      final embed = {
        'title': '🔔 Test Notification',
        'description': 'Discord webhook is working correctly!',
        'color': _colorCompleted,
        'fields': [
          {
            'name': '✅ Status',
            'value': 'Connection successful',
            'inline': true,
          },
          {
            'name': '⏰ Time',
            'value': DateTime.now().toString(),
            'inline': true,
          },
        ],
        'footer': {
          'text': 'Lalamove Delivery System',
        },
        'timestamp': DateTime.now().toUtc().toIso8601String(),
      };

      return await _sendWebhook(embed: embed);
    } catch (e) {
      print('❌ Test webhook failed: $e');
      return false;
    }
  }
}
