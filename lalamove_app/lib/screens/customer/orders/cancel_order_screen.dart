import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/order_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

class CancelOrderScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const CancelOrderScreen({
    Key? key,
    required this.order,
  }) : super(key: key);

  @override
  State<CancelOrderScreen> createState() => _CancelOrderScreenState();
}

class _CancelOrderScreenState extends State<CancelOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _reasonController = TextEditingController();
  String? _selectedCancelType;
  bool _isLoading = false;

  static const _cancelTypeValues = [
    'customer_request',
    'out_of_stock',
    'wrong_address',
    'duplicate_order',
    'change_mind',
    'other',
  ];

  String _cancelTypeLabel(BuildContext context, String value) {
    switch (value) {
      case 'customer_request':
        return tr(context, 'Yêu cầu của khách hàng', 'Customer request');
      case 'out_of_stock':
        return tr(context, 'Hết hàng', 'Out of stock');
      case 'wrong_address':
        return tr(context, 'Địa chỉ sai', 'Wrong address');
      case 'duplicate_order':
        return tr(context, 'Đơn hàng trùng lặp', 'Duplicate order');
      case 'change_mind':
        return tr(context, 'Thay đổi ý định', 'Changed my mind');
      case 'other':
      default:
        return tr(context, 'Lý do khác', 'Other reason');
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  String _getStatusText(BuildContext context, String status) {
    final statusMap = {
      'pending': tr(context, 'Chờ xử lý', 'Pending'),
      'processing': tr(context, 'Đang xử lý', 'Processing'),
      'confirmed': tr(context, 'Đã xác nhận', 'Confirmed'),
      'shipped': tr(context, 'Đang giao', 'Shipped'),
      'in_transit': tr(context, 'Đang vận chuyển', 'In transit'),
      'delivered': tr(context, 'Đã giao', 'Delivered'),
      'cancelled': tr(context, 'Đã hủy', 'Cancelled'),
    };
    return statusMap[status] ?? status;
  }

  bool _canCancel() {
    final status = widget.order['status'] as String;
    const cannotCancelStatuses = ['delivered', 'cancelled', 'shipped', 'in_transit'];
    return !cannotCancelStatuses.contains(status);
  }

  Future<void> _submitCancellation() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCancelType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(context, 'Vui lòng chọn lý do hủy đơn', 'Please select a cancel reason'),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(tr(dialogContext, 'Xác nhận hủy đơn', 'Confirm cancellation')),
        content: Text(
          tr(
            dialogContext,
            'Bạn có chắc chắn muốn hủy đơn hàng này?\n\n'
            'Hành động này không thể hoàn tác.',
            'Are you sure you want to cancel this order?\n\n'
            'This action cannot be undone.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(tr(dialogContext, 'Quay lại', 'Go back')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: Text(tr(dialogContext, 'Hủy đơn', 'Cancel order')),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      final success = await orderProvider.cancelOrder(
        orderId: widget.order['id'],
        reason: _reasonController.text.trim(),
        cancelType: _selectedCancelType!,
        token: authProvider.token,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tr(context, 'Đơn hàng đã được hủy thành công',
                  'Order cancelled successfully'),
            ),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              orderProvider.error ??
                  tr(context, 'Hủy đơn hàng thất bại', 'Failed to cancel order'),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${tr(context, 'Lỗi', 'Error')}: ${error.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canCancel = _canCancel();

    return Scaffold(
      appBar: AppBar(
        title: Text(tr(context, 'Hủy đơn hàng', 'Cancel order')),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: !canCancel
          ? _buildCannotCancelView()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildOrderInfo(),
                    const SizedBox(height: 24),
                    _buildCancelTypeSelection(),
                    const SizedBox(height: 24),
                    _buildReasonInput(),
                    const SizedBox(height: 24),
                    _buildWarningBox(),
                    const SizedBox(height: 32),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCannotCancelView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.block,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              tr(context, 'Không thể hủy đơn hàng', 'Cannot cancel this order'),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                context,
                'Đơn hàng ở trạng thái "${_getStatusText(context, widget.order['status'])}" không thể hủy.\n\n'
                'Vui lòng liên hệ bộ phận hỗ trợ nếu cần trợ giúp.',
                'Orders with status "${_getStatusText(context, widget.order['status'])}" cannot be cancelled.\n\n'
                'Please contact support if you need help.',
              ),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back),
              label: Text(tr(context, 'Quay lại', 'Go back')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderInfo() {
    final total = widget.order['total_amount'];
    final totalText = total is num
        ? '${total.toStringAsFixed(0)} đ'
        : '${total ?? 0} đ';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(context, 'Thông tin đơn hàng', 'Order information'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              tr(context, 'Mã đơn:', 'Order ID:'),
              '${widget.order['order_number']}',
            ),
            _buildInfoRow(
              tr(context, 'Trạng thái:', 'Status:'),
              _getStatusText(context, widget.order['status']),
            ),
            _buildInfoRow(tr(context, 'Tổng tiền:', 'Total:'), totalText),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelTypeSelection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(context, 'Lý do hủy đơn *', 'Cancel reason *'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ..._cancelTypeValues.map((value) {
          return RadioListTile<String>(
            title: Text(_cancelTypeLabel(context, value)),
            value: value,
            groupValue: _selectedCancelType,
            onChanged: (v) {
              setState(() => _selectedCancelType = v);
            },
            activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
          );
        }),
      ],
    );
  }

  Widget _buildReasonInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr(context, 'Chi tiết lý do *', 'Reason details *'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _reasonController,
          maxLines: 4,
          maxLength: 500,
          decoration: InputDecoration(
            hintText: tr(
              context,
              'Nhập chi tiết lý do hủy đơn (tối thiểu 5 ký tự)...',
              'Enter cancel reason details (min 5 characters)...',
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return tr(context, 'Vui lòng nhập lý do hủy đơn',
                  'Please enter a cancel reason');
            }
            if (value.trim().length < 5) {
              return tr(context, 'Lý do phải có ít nhất 5 ký tự',
                  'Reason must be at least 5 characters');
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildWarningBox() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        border: Border.all(color: Colors.orange),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_amber, color: Colors.orange[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              tr(
                context,
                'Lưu ý: Sau khi hủy đơn, bạn không thể hoàn tác. '
                'Nếu đã thanh toán, tiền sẽ được hoàn lại trong 3-5 ngày làm việc.',
                'Note: After cancelling, this cannot be undone. '
                'If already paid, refunds take 3–5 business days.',
              ),
              style: TextStyle(
                fontSize: 13,
                color: Colors.orange[900],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _submitCancellation,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: _isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                tr(context, 'Xác nhận hủy đơn', 'Confirm cancellation'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }
}
