import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';
import '../utils/constants.dart';
import '../services/qr_service.dart';
import '../services/discord_webhook_service.dart';
import '../services/session_manager.dart';

class FindingDriverBannerState {
  final int orderId;
  final String? orderNumber;

  FindingDriverBannerState({
    required this.orderId,
    this.orderNumber,
  });
}

class OrderProvider with ChangeNotifier {
  bool _isLoading = false;
  List<Map<String, dynamic>> _orders = [];
  Map<String, dynamic>? _currentOrder;
  Map<String, dynamic>? _lastCreatedOrder;
  FindingDriverBannerState? _findingDriverBanner;
  Timer? _findingDriverPollTimer;
  String? _error;
  
  bool get isLoading => _isLoading;
  List<Map<String, dynamic>> get orders => _orders;
  Map<String, dynamic>? get currentOrder => _currentOrder;
  Map<String, dynamic>? get lastCreatedOrder => _lastCreatedOrder;
  FindingDriverBannerState? get findingDriverBanner => _findingDriverBanner;
  String? get error => _error;
  
  Future<bool> createOrder({
    required String restaurantName,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    required String deliveryAddress,
    double deliveryFee = 0,
    String? deliveryPhone,
    String? notes,
    String? token,
  }) async {
    if (token == null) {
      print('❌ createOrder: Token is null');
      return false;
    }
    
    print('📡 createOrder: Creating order...');
    print('   Token: ${token.substring(0, 20)}...');
    
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.ordersEndpoint}'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'restaurant_name': restaurantName,
          'items': items,
          'total_amount': totalAmount,
          'delivery_fee': deliveryFee,
          'delivery_address': deliveryAddress,
          'delivery_phone': deliveryPhone,
          'notes': notes,
        }),
      );
      
      print('📥 createOrder: Status ${response.statusCode}');
      print('   Response: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');
      
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        print('✅ createOrder: Success!');
        if (data['status'] == 'success') {
          final createdOrder = data['data'];
          int? orderId;
          
          // Try to parse order ID safely
          try {
            if (createdOrder['order'] != null) {
              _lastCreatedOrder = Map<String, dynamic>.from(createdOrder['order']);
              orderId = int.parse(_lastCreatedOrder!['id'].toString());
            } else if (createdOrder['id'] != null) {
              _lastCreatedOrder = Map<String, dynamic>.from(createdOrder);
              orderId = int.parse(_lastCreatedOrder!['id'].toString());
            }
          } catch (e) {
            print('⚠️ Could not parse order ID: $e');
          }
          
          // Send Discord notification if we have valid order ID
          if (orderId != null) {
            print('📤 Sending Discord notification for order #$orderId...');
            
            // Generate QR code image
            final qrData = QrService.generateOrderQrData(orderId);
            final qrImageBytes = await QrService.generateQrImageBytes(
              data: qrData,
              size: 400.0,
            );
            
            // Send Discord notification asynchronously (don't wait)
            DiscordWebhookService.sendOrderNotification(
              orderId: orderId,
              pickupAddress: restaurantName,
              customerPhone: deliveryPhone ?? 'Không có',
              deliveryAddress: deliveryAddress,
              totalAmount: totalAmount,
              itemCount: items.length,
              notes: notes,
              qrImageBytes: qrImageBytes,
            ).then((success) {
              if (success) {
                print('✅ Discord notification sent for order #$orderId');
              } else {
                print('⚠️ Failed to send Discord notification');
              }
            }).catchError((error) {
              print('❌ Discord notification error: $error');
            });
          } else {
            print('⚠️ Order ID not found in response, skipping Discord notification');
          }
          
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = data['message'] ?? 'Tạo đơn hàng thất bại';
          print('❌ createOrder: ${_error}');
        }
      } else if (SessionManager.isAuthError(response.statusCode)) {
        _error = 'Phiên đăng nhập đã hết hạn';
        print('❌ createOrder: HTTP ${response.statusCode} - ${_error}');
        SessionManager.handleSessionExpired();
      } else {
        final data = json.decode(response.body);
        _error = data['message'] ?? 'Tạo đơn hàng thất bại';
        print('❌ createOrder: HTTP ${response.statusCode} - ${_error}');
      }
    } catch (e) {
      _error = 'Lỗi kết nối: ${e.toString()}';
      print('❌ createOrder: Exception - ${_error}');
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }
  
  Future<bool> getOrders({
    String? token,
    String? status,
    bool silent = false,
  }) async {
    if (token == null) {
      print('❌ getOrders: Token is null');
      return false;
    }
    
    if (!silent) {
      _isLoading = true;
      _error = null;
      notifyListeners();
    }
    
    try {
      String url = '${AppConstants.apiBaseUrl}${AppConstants.ordersEndpoint}?limit=100';
      if (status != null) {
        url += '?status=$status';
      }
      
      print('📡 getOrders: Fetching from $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      
      print('📥 getOrders: Status ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('📦 getOrders: Response data: ${data['status']}');
        
        if (data['status'] == 'success') {
          _orders = List<Map<String, dynamic>>.from(data['data']['orders']);
          print('✅ getOrders: Loaded ${_orders.length} orders');
          if (!silent) {
            _isLoading = false;
          }
          notifyListeners();
          return true;
        } else {
          _error = data['message'] ?? 'Lấy danh sách đơn hàng thất bại';
          print('❌ getOrders: Error - $_error');
        }
      } else if (SessionManager.isAuthError(response.statusCode)) {
        _error = 'Phiên đăng nhập đã hết hạn';
        print('❌ getOrders: HTTP ${response.statusCode} - $_error');
        SessionManager.handleSessionExpired();
      } else {
        final data = json.decode(response.body);
        _error = data['message'] ?? 'Lấy danh sách đơn hàng thất bại';
        print('❌ getOrders: HTTP ${response.statusCode} - $_error');
      }
    } catch (e) {
      _error = 'Lỗi kết nối: ${e.toString()}';
      print('❌ getOrders: Exception - $_error');
    }
    
    if (!silent) {
      _isLoading = false;
    }
    notifyListeners();
    return false;
  }
  
  Timer? _ordersWatchTimer;
  int? _switchToCompletedTabToken;

  /// Báo OrdersScreen chuyển sang tab "Đã hoàn thành" (rồi reset).
  int? consumeCompletedTabSwitch() {
    final token = _switchToCompletedTabToken;
    _switchToCompletedTabToken = null;
    return token;
  }

  void startOrdersWatch(String? token) {
    _ordersWatchTimer?.cancel();
    if (token == null) return;

    _pollOrdersForUpdates(token);
    _ordersWatchTimer = Timer.periodic(
      const Duration(seconds: 6),
      (_) => _pollOrdersForUpdates(token),
    );
  }

  void stopOrdersWatch() {
    _ordersWatchTimer?.cancel();
    _ordersWatchTimer = null;
  }

  Future<void> _pollOrdersForUpdates(String token) async {
    final previousStatuses = <int, String>{};
    for (final order in _orders) {
      final id = int.tryParse(order['id']?.toString() ?? '');
      if (id == null) continue;
      previousStatuses[id] = OrderStatus.normalize(order['status']?.toString());
    }

    final ok = await getOrders(token: token, silent: true);
    if (!ok) return;

    for (final entry in previousStatuses.entries) {
      Map<String, dynamic>? updated;
      for (final order in _orders) {
        if (int.tryParse(order['id']?.toString() ?? '') == entry.key) {
          updated = order;
          break;
        }
      }
      if (updated == null) continue;

      final oldStatus = entry.value;
      final newStatus = OrderStatus.normalize(updated['status']?.toString());
      if (OrderStatus.isActive(oldStatus) && OrderStatus.isCompleted(newStatus)) {
        _notifyOrderDelivered(updated);
      }
    }
  }

  final Set<int> _deliveredNotifiedIds = {};

  void _notifyOrderDelivered(Map<String, dynamic> order) {
    final id = int.tryParse(order['id']?.toString() ?? '');
    if (id != null) {
      if (_deliveredNotifiedIds.contains(id)) return;
      _deliveredNotifiedIds.add(id);
    }
    final code = order['order_number']?.toString() ??
        'ĐH-${order['id']?.toString() ?? ''}';
    SessionManager.showSnackBar(
      message: 'Giao hàng thành công! Đơn $code đã chuyển sang tab Đã hoàn thành.',
      backgroundColor: AppColors.success,
      duration: const Duration(seconds: 5),
    );
    _switchToCompletedTabToken = DateTime.now().millisecondsSinceEpoch;
    notifyListeners();
  }

  Future<bool> getOrderDetails(int orderId, String token) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.ordersEndpoint}/$orderId'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          _currentOrder = data['data']['order'];
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = data['message'] ?? 'Lấy chi tiết đơn hàng thất bại';
        }
      } else if (SessionManager.isAuthError(response.statusCode)) {
        _error = 'Phiên đăng nhập đã hết hạn';
        SessionManager.handleSessionExpired();
      } else {
        final data = json.decode(response.body);
        _error = data['message'] ?? 'Lấy chi tiết đơn hàng thất bại';
      }
    } catch (e) {
      _error = 'Lỗi kết nối: ${e.toString()}';
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }
  
  Future<bool> cancelOrder({
    required int orderId,
    required String reason,
    required String cancelType,
    String? token,
  }) async {
    // Get token from AuthProvider if not provided
    if (token == null) {
      _error = 'Vui lòng đăng nhập lại';
      notifyListeners();
      return false;
    }
    
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.ordersEndpoint}/$orderId/cancel'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'reason': reason,
          'cancel_type': cancelType,
        }),
      );
      
      final data = json.decode(response.body);
      
      if (response.statusCode == 200) {
        if (data['status'] == 'success') {
          // Update local order if it's the current order
          if (_currentOrder != null && _currentOrder!['id'] == orderId) {
            _currentOrder!['status'] = 'cancelled';
          }
          
          // Update order in list
          final orderIndex = _orders.indexWhere((order) => order['id'] == orderId);
          if (orderIndex != -1) {
            _orders[orderIndex]['status'] = 'cancelled';
          }
          
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = data['message'] ?? 'Hủy đơn hàng thất bại';
        }
      } else if (response.statusCode == 400) {
        // Validation error or cannot cancel
        _error = data['message'] ?? 'Không thể hủy đơn hàng này';
        
        // If the error says order is being delivered or requires support
        if (data['requires_support'] == true) {
          _error = 'Đơn hàng đã xử lý quá lâu. Vui lòng liên hệ hỗ trợ để hủy.';
        } else if (data['current_status'] != null) {
          _error = 'Không thể hủy đơn hàng ở trạng thái: ${data['current_status']}';
        }
      } else if (response.statusCode == 404) {
        _error = 'Không tìm thấy đơn hàng hoặc bạn không có quyền hủy đơn này';
      } else if (SessionManager.isAuthError(response.statusCode)) {
        _error = 'Phiên đăng nhập đã hết hạn';
        SessionManager.handleSessionExpired();
      } else {
        _error = data['message'] ?? 'Hủy đơn hàng thất bại';
      }
    } catch (e) {
      _error = 'Lỗi kết nối: ${e.toString()}';
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }
  
  Future<bool> updateOrderStatus(int orderId, String status, String token, {String? notes}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final response = await http.put(
        Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.ordersEndpoint}/$orderId/status'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'status': status,
          'notes': notes,
        }),
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') {
          // Update local order if it's the current order
          if (_currentOrder != null && _currentOrder!['id'] == orderId) {
            _currentOrder!['status'] = status;
          }
          
          // Update order in list
          final orderIndex = _orders.indexWhere((order) => order['id'] == orderId);
          if (orderIndex != -1) {
            _orders[orderIndex]['status'] = status;
          }
          
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = data['message'] ?? 'Cập nhật trạng thái thất bại';
        }
      } else {
        final data = json.decode(response.body);
        _error = data['message'] ?? 'Cập nhật trạng thái thất bại';
      }
    } catch (e) {
      _error = 'Lỗi kết nối: ${e.toString()}';
    }
    
    _isLoading = false;
    notifyListeners();
    return false;
  }
  
  void clearError() {
    _error = null;
    notifyListeners();
  }
  
  void clearCurrentOrder() {
    _currentOrder = null;
    notifyListeners();
  }

  /// Hiển thị banner "Đang tìm tài xế" trên trang chủ — tắt khi có tài xế.
  void startFindingDriverBanner({
    required int orderId,
    String? orderNumber,
    String? token,
  }) {
    _findingDriverPollTimer?.cancel();

    _findingDriverBanner = FindingDriverBannerState(
      orderId: orderId,
      orderNumber: orderNumber,
    );
    notifyListeners();

    if (token != null) {
      _pollFindingDriverStatus(orderId, token);
      _findingDriverPollTimer = Timer.periodic(
        const Duration(seconds: 5),
        (_) => _pollFindingDriverStatus(orderId, token),
      );
    }
  }

  Future<void> _pollFindingDriverStatus(int orderId, String token) async {
    if (_findingDriverBanner == null) return;

    try {
      final response = await http.get(
        Uri.parse('${AppConstants.apiBaseUrl}${AppConstants.ordersEndpoint}/$orderId'),
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode != 200) return;

      final data = json.decode(response.body);
      if (data['status'] != 'success') return;

      final order = data['data']['order'] as Map<String, dynamic>?;
      if (order == null || _findingDriverBanner == null) return;

      final hasDriver = order['shipper_id'] != null ||
          order['driver_id'] != null ||
          order['driver_name'] != null;
      final status = OrderStatus.normalize(order['status']?.toString());
      final assigned = hasDriver ||
          status == OrderStatus.assignedToDriver ||
          status == OrderStatus.inTransit ||
          status == 'delivering';

      if (assigned) {
        final driverName = order['driver_name']?.toString();
        await getOrders(token: token);
        _notifyDriverFound(driverName);
        dismissFindingDriverBanner();
      }
    } catch (_) {
      // Giữ banner, thử lại ở lần poll sau.
    }
  }

  void dismissFindingDriverBanner() {
    _findingDriverPollTimer?.cancel();
    _findingDriverBanner = null;
    notifyListeners();
  }

  void _notifyDriverFound(String? driverName) {
    final message = driverName != null && driverName.trim().isNotEmpty
        ? 'Tìm tài xế thành công! Tài xế: $driverName'
        : 'Tìm tài xế thành công!';
    SessionManager.showSnackBar(
      message: message,
      backgroundColor: AppColors.success,
      duration: const Duration(seconds: 4),
    );
  }

  /// Bật banner sau khi đặt hàng (fallback lấy id đơn mới nhất nếu cần).
  Future<void> showFindingDriverAfterOrder({required String? token}) async {
    if (token != null) {
      await getOrders(token: token);
    }

    int? orderId;
    if (_lastCreatedOrder != null) {
      orderId = int.tryParse(_lastCreatedOrder!['id']?.toString() ?? '');
    }
    if (orderId == null && _orders.isNotEmpty) {
      orderId = int.tryParse(_orders.first['id']?.toString() ?? '');
    }
    if (orderId == null) return;

    startFindingDriverBanner(
      orderId: orderId,
      token: token,
    );
  }

  @override
  void dispose() {
    _findingDriverPollTimer?.cancel();
    _ordersWatchTimer?.cancel();
    super.dispose();
  }
}
