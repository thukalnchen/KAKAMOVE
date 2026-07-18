import 'package:flutter/material.dart';

import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

class _BizField {
  final String name;
  final String enName;
  final bool hasSubcategory;
  const _BizField(this.name, this.enName, {this.hasSubcategory = false});
}

const List<_BizField> _kBusinessFields = [
  _BizField('Sản xuất và chế biến', 'Manufacturing and processing', hasSubcategory: true),
  _BizField('Bán sỉ và bán lẻ', 'Wholesale and retail', hasSubcategory: true),
  _BizField('Thương mại điện tử', 'E-commerce', hasSubcategory: true),
  _BizField('Di chuyển cá nhân', 'Personal mobility'),
  _BizField('In quảng cáo', 'Advertising printing'),
  _BizField('Triển lãm sự kiện', 'Events and exhibitions'),
  _BizField('Cải tạo', 'Renovation'),
  _BizField('Giao nhận hàng hóa hậu cần', 'Logistics and freight'),
  _BizField('Phục vụ khách sạn', 'Hospitality'),
  _BizField('Tái chế', 'Recycling'),
  _BizField('Công ty vận chuyển', 'Transportation company'),
];

/// Danh sách "Lĩnh vực" hoạt động — chọn xong trả kết quả về màn Hồ sơ.
class BusinessFieldScreen extends StatelessWidget {
  const BusinessFieldScreen({super.key});

  static String labelFor(BuildContext context, String? stored) {
    if (stored == null || stored.isEmpty) {
      return tr(context, 'Áp dụng', 'Apply');
    }
    for (final field in _kBusinessFields) {
      if (field.name == stored) {
        return tr(context, field.name, field.enName);
      }
    }
    return stored;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        centerTitle: true,
        title: Text(
          tr(context, 'Lĩnh vực', 'Industry'),
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
      ),
      body: ListView.separated(
        itemCount: _kBusinessFields.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final field = _kBusinessFields[index];
          return InkWell(
            onTap: () => Navigator.pop(context, field.name),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      tr(context, field.name, field.enName),
                      style: const TextStyle(fontSize: 15, color: AppColors.dark),
                    ),
                  ),
                  if (field.hasSubcategory)
                    const Icon(Icons.chevron_right, color: AppColors.grey),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
