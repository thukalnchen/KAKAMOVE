import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/vehicle_type.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/currency_formatter.dart';
import '../../../utils/tr.dart';

class LalamoveOrderSummaryScreen extends StatefulWidget {
  final VehicleType vehicle;
  final Map<String, dynamic> pickupLocation;
  final Map<String, dynamic> dropoffLocation;
  final Map<String, dynamic> distanceData;
  final Map<String, dynamic> priceData;
  final Map<String, bool> selectedServices;
  final double extraWeight;

  const LalamoveOrderSummaryScreen({
    super.key,
    required this.vehicle,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.distanceData,
    required this.priceData,
    required this.selectedServices,
    required this.extraWeight,
  });

  @override
  State<LalamoveOrderSummaryScreen> createState() => _LalamoveOrderSummaryScreenState();
}

class _LalamoveOrderSummaryScreenState extends State<LalamoveOrderSummaryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _recipientNameController = TextEditingController();
  final _recipientPhoneController = TextEditingController();
  final _notesController = TextEditingController();
  final _scrollController = ScrollController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _prefillRecipientFromDropoff();
  }

  void _prefillRecipientFromDropoff() {
    final drop = widget.dropoffLocation;
    final name = (drop['contactName'] ?? drop['name'] ?? '').toString().trim();
    final phone = (drop['phone'] ?? '').toString().trim();
    if (name.isNotEmpty) _recipientNameController.text = name;
    if (phone.isNotEmpty) _recipientPhoneController.text = phone;
  }

  @override
  void dispose() {
    _recipientNameController.dispose();
    _recipientPhoneController.dispose();
    _notesController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    print('🔵 _submitOrder: Confirm Order clicked!');
    
    if (!_formKey.currentState!.validate()) {
      print('❌ _submitOrder: Form validation failed');
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              context,
              'Vui lòng điền tên và số điện thoại người nhận',
              'Please fill in recipient name and phone number',
            ),
          ),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);

      print('✅ _submitOrder: Preparing order data...');
      print('   Pickup: ${widget.pickupLocation['address']}');
      print('   Dropoff: ${widget.dropoffLocation['address']}');
      print('   Vehicle: ${widget.vehicle.name}');
      print('   Total: ${widget.priceData['total']}đ');
      
      // Call API to create order using OrderProvider.createOrder
      final success = await orderProvider.createOrder(
        restaurantName: widget.pickupLocation['address'] ?? 'Điểm đón hàng',
        items: [
          {
            'name': 'Dịch vụ giao hàng - ${widget.vehicle.name}',
            'quantity': 1,
            'price': widget.priceData['total'] ?? 0,
          }
        ],
        totalAmount: (widget.priceData['total'] ?? 0).toDouble(),
        deliveryAddress: widget.dropoffLocation['address'] ?? '',
        deliveryFee: (widget.priceData['baseFare'] ?? 0).toDouble(),
        deliveryPhone: _recipientPhoneController.text.trim(),
        notes: [
          '${tr(context, 'Người nhận', 'Recipient')}: ${_recipientNameController.text.trim()}',
          if (_notesController.text.trim().isNotEmpty) _notesController.text.trim(),
          'Distance: ${widget.distanceData['distance']?['text'] ?? ''}, Duration: ${widget.distanceData['duration']?['text'] ?? ''}',
        ].where((s) => s.isNotEmpty).join(' | '),
        token: authProvider.token,
      );

      if (mounted) {
        if (success) {
          print('✅ _submitOrder: Order created successfully!');
          
          // Reload orders
          await orderProvider.getOrders(token: authProvider.token);
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                tr(context, 'Đặt hàng thành công!', 'Order placed successfully!'),
              ),
              backgroundColor: AppColors.success,
            ),
          );
          
          // Navigate back to home
          Navigator.of(context).popUntil((route) => route.isFirst);
        } else {
          print('❌ _submitOrder: Order creation failed');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                orderProvider.error ??
                    tr(context, 'Đặt hàng thất bại', 'Order placement failed'),
              ),
              backgroundColor: AppColors.danger,
            ),
          );
        }
      }
    } catch (e) {
      print('❌ _submitOrder: Exception - $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${tr(context, 'Lỗi khi tạo đơn hàng', 'Error creating order')}: $e',
            ),
            backgroundColor: AppColors.danger,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  String _formatDurationLabel(BuildContext context) {
    final duration = widget.distanceData['duration'];
    if (duration == null) return '';
    final value = duration['value'];
    final minutes = value is num
        ? (value / 60).ceil()
        : int.tryParse('${duration['text']}'.replaceAll(RegExp(r'[^0-9]'), '')) ??
            0;
    return tr(context, '$minutes phút', '$minutes min');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.dark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          tr(context, 'Tóm tắt đơn hàng', 'Order summary'),
          style: const TextStyle(
            color: AppColors.dark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Route Information
                    _buildRouteCard(),
                    const SizedBox(height: 16),

                    // Vehicle Information
                    _buildVehicleCard(),
                    const SizedBox(height: 16),

                    // Additional Services
                    if (_hasServices()) ...[
                      _buildServicesCard(),
                      const SizedBox(height: 16),
                    ],

                    // Recipient Information
                    _buildRecipientForm(),
                    const SizedBox(height: 16),

                    // Notes
                    _buildNotesField(),
                    const SizedBox(height: 16),

                    // Price Breakdown
                    _buildPriceBreakdown(),
                  ],
                ),
              ),
            ),

            // Bottom Action Bar
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  bool _hasServices() {
    return widget.selectedServices.values.any((selected) => selected);
  }

  Widget _buildRouteCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'Tuyến đường giao hàng', 'Delivery route'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 16),
          
          // Pickup
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 4),
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primary, width: 3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(context, 'Điểm đón', 'Pickup'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.pickupLocation['fullAddress'] ?? widget.pickupLocation['address'],
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.dark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          // Connecting line
          Container(
            margin: const EdgeInsets.only(left: 5),
            width: 2,
            height: 24,
            color: AppColors.lightGrey,
          ),
          
          // Dropoff
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(context, 'Điểm giao', 'Drop-off'),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.dropoffLocation['fullAddress'] ?? widget.dropoffLocation['address'],
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.dark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const Divider(height: 32),
          
          // Distance and Duration
          Row(
            children: [
              Expanded(
                child: _buildInfoChip(
                  icon: Icons.straighten,
                  label: widget.distanceData['distance']['text'],
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoChip(
                  icon: Icons.access_time,
                  label: _formatDurationLabel(context),
                  color: AppColors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Image.asset(
                widget.vehicle.assetPath,
                width: 48,
                height: 48,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  widget.vehicle.icon,
                  size: 32,
                  color: widget.vehicle.iconColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.vehicle.displayName(context),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.dark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.vehicle.displayMaxWeight(context)} • ${widget.vehicle.displayDimensions(context)}',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _translateAppliedService(BuildContext context, String service) {
    if (service.startsWith('Người phụ')) {
      return service.replaceFirst(
        'Người phụ',
        tr(context, 'Người phụ', 'Helper'),
      );
    }
    if (service.startsWith('Khứ hồi')) {
      return tr(context, 'Khứ hồi (+70%)', 'Round trip (+70%)');
    }
    if (service.startsWith('Giao đến bến xe')) {
      return tr(
        context,
        'Giao đến bến xe/nhà ga (+20k)',
        'Station/bus terminal delivery (+20k)',
      );
    }
    if (service.startsWith('Tăng trọng tải')) {
      return service.replaceFirst(
        'Tăng trọng tải',
        tr(context, 'Tăng trọng tải', 'Extra weight'),
      );
    }
    return service;
  }

  Widget _buildServicesCard() {
    final services = widget.priceData['servicesApplied'] as List<String>? ?? [];
    
    if (services.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'Dịch vụ thêm', 'Add-on services'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 12),
          ...services.map((service) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.check_circle, color: AppColors.success, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _translateAppliedService(context, service),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.dark,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildRecipientForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'Thông tin người nhận', 'Recipient information'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 16),
          
          // Recipient Name
          TextFormField(
            controller: _recipientNameController,
            decoration: InputDecoration(
              labelText: tr(context, 'Tên người nhận', 'Recipient name'),
              hintText: tr(context, 'Nhập tên người nhận', 'Enter recipient name'),
              prefixIcon: const Icon(Icons.person_outline),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.lightGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return tr(context, 'Vui lòng nhập tên người nhận',
                    'Please enter recipient name');
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          
          // Recipient Phone
          TextFormField(
            controller: _recipientPhoneController,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: tr(context, 'Số điện thoại người nhận', 'Recipient phone'),
              hintText: tr(context, 'Nhập số điện thoại', 'Enter phone number'),
              prefixIcon: const Icon(Icons.phone_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.lightGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.isEmpty) {
                return tr(context, 'Vui lòng nhập số điện thoại',
                    'Please enter phone number');
              }
              // VN: 9–11 số (có/không số 0 đầu, hoặc +84)
              if (digits.length < 9 || digits.length > 11) {
                return tr(context, 'Số điện thoại không hợp lệ',
                    'Invalid phone number');
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotesField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'Ghi chú (không bắt buộc)', 'Notes (optional)'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _notesController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: tr(
                context,
                'Thêm hướng dẫn đặc biệt (nếu có)...',
                'Add special instructions (if any)...',
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.lightGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.primary, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown() {
    final baseFare = widget.priceData['baseFare'] ?? 0;
    final servicesCost = widget.priceData['servicesCost'] ?? 0;
    final roundTripCost = widget.priceData['roundTripCost'] ?? 0;
    final total = widget.priceData['total'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.primary.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'Chi tiết giá', 'Price details'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),
          const SizedBox(height: 16),
          
          _buildPriceRow(
            tr(context, 'Giá cơ bản', 'Base fare'),
            baseFare,
            isSubtotal: false,
          ),
          
          if (servicesCost > 0) ...[
            const SizedBox(height: 8),
            _buildPriceRow(
              tr(context, 'Phụ phí dịch vụ', 'Service fees'),
              servicesCost,
              isSubtotal: false,
              isPositive: true,
            ),
          ],
          
          if (roundTripCost > 0) ...[
            const SizedBox(height: 8),
            _buildPriceRow(
              tr(context, 'Khứ hồi (+70%)', 'Round trip (+70%)'),
              roundTripCost,
              isSubtotal: false,
              isPositive: true,
            ),
          ],
          
          const Divider(height: 24),
          
          _buildPriceRow(
            tr(context, 'Tổng cộng', 'Total'),
            total,
            isSubtotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {required bool isSubtotal, bool isPositive = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isSubtotal ? 16 : 14,
            fontWeight: isSubtotal ? FontWeight.bold : FontWeight.normal,
            color: isSubtotal ? AppColors.dark : AppColors.grey,
          ),
        ),
        Text(
          formatVndSigned(amount, showPlus: isPositive && !isSubtotal),
          style: TextStyle(
            fontSize: isSubtotal ? 18 : 14,
            fontWeight: isSubtotal ? FontWeight.bold : FontWeight.w600,
            color: isSubtotal ? AppColors.primary : AppColors.dark,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    final total = widget.priceData['total'] ?? 0;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tr(context, 'Tổng số tiền', 'Total amount'),
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formatVnd(total),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: AppColors.grey,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        tr(context, 'Xác nhận đặt hàng', 'Confirm order'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

