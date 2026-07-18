import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/auth_provider.dart';
import '../../../services/app_settings_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

const List<String> _kBusinessFieldOptions = [
  'Sản xuất và chế biến',
  'Bán sỉ và bán lẻ',
  'Thương mại điện tử',
  'Di chuyển cá nhân',
  'In quảng cáo',
  'Triển lãm sự kiện',
  'Cải tạo',
  'Giao nhận hàng hóa hậu cần',
  'Phục vụ khách sạn',
  'Tái chế',
  'Công ty vận chuyển',
];

const List<String> _kBusinessFieldOptionsEn = [
  'Manufacturing & processing',
  'Wholesale & retail',
  'E-commerce',
  'Personal mobility',
  'Printing & advertising',
  'Events & exhibitions',
  'Renovation',
  'Logistics & freight',
  'Hospitality',
  'Recycling',
  'Transport company',
];

const List<String> _kMonthlyVolumeOptions = [
  'Dưới 50 đơn/tháng',
  '50 - 200 đơn/tháng',
  '200 - 500 đơn/tháng',
  'Trên 500 đơn/tháng',
];

const List<String> _kMonthlyVolumeOptionsEn = [
  'Under 50 orders/month',
  '50–200 orders/month',
  '200–500 orders/month',
  'Over 500 orders/month',
];

/// "Thêm Hồ sơ Doanh nghiệp Miễn phí" — lưu tạm trong bộ nhớ.
class BusinessProfileScreen extends StatefulWidget {
  const BusinessProfileScreen({super.key});

  @override
  State<BusinessProfileScreen> createState() => _BusinessProfileScreenState();
}

class _BusinessProfileScreenState extends State<BusinessProfileScreen> {
  late final TextEditingController _nameController;
  final TextEditingController _companyController = TextEditingController();
  String? _selectedField;
  String? _selectedVolume;

  bool get _canSubmit =>
      _nameController.text.trim().isNotEmpty &&
      _companyController.text.trim().isNotEmpty &&
      _selectedField != null &&
      _selectedVolume != null;

  @override
  void initState() {
    super.initState();
    final userName = context.read<AuthProvider>().user?.name ?? '';
    _nameController = TextEditingController(text: userName);
    final existing = AppSettingsStore.businessProfile;
    if (existing != null) {
      _companyController.text = existing.companyName;
      _selectedField = existing.field;
      _selectedVolume = existing.monthlyVolume;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_canSubmit) return;

    AppSettingsStore.businessProfile = BusinessProfileInfo(
      contactName: _nameController.text.trim(),
      companyName: _companyController.text.trim(),
      field: _selectedField!,
      monthlyVolume: _selectedVolume!,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(
            context,
            'Đã gửi hồ sơ doanh nghiệp, chúng tôi sẽ liên hệ sớm nhất',
            'Business profile submitted. We will contact you soon.',
          ),
        ),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.pop(context);
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AppColors.grey, fontSize: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E5E5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary),
      ),
      contentPadding: const EdgeInsets.all(14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                context,
                'Cho chúng tôi biết thêm về doanh nghiệp của bạn',
                'Tell us more about your business',
              ),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _nameController,
              onChanged: (_) => setState(() {}),
              decoration: _fieldDecoration(tr(context, 'Tên', 'Name')),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _companyController,
              onChanged: (_) => setState(() {}),
              decoration: _fieldDecoration(
                tr(context, 'Tên công ty (Giấy Phép Kinh Doanh)', 'Company name (Business license)'),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedField,
              decoration: _fieldDecoration(tr(context, 'Lĩnh vực', 'Industry')),
              icon: const Icon(Icons.keyboard_arrow_down),
              items: List.generate(
                _kBusinessFieldOptions.length,
                (index) => DropdownMenuItem(
                  value: _kBusinessFieldOptions[index],
                  child: Text(
                    tr(context, _kBusinessFieldOptions[index], _kBusinessFieldOptionsEn[index]),
                  ),
                ),
              ),
              onChanged: (value) => setState(() => _selectedField = value),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: _selectedVolume,
              decoration: _fieldDecoration(
                tr(context, 'Khối lượng giao hàng ước tính hàng tháng', 'Estimated monthly delivery volume'),
              ),
              icon: const Icon(Icons.keyboard_arrow_down),
              items: List.generate(
                _kMonthlyVolumeOptions.length,
                (index) => DropdownMenuItem(
                  value: _kMonthlyVolumeOptions[index],
                  child: Text(
                    tr(context, _kMonthlyVolumeOptions[index], _kMonthlyVolumeOptionsEn[index]),
                  ),
                ),
              ),
              onChanged: (value) => setState(() => _selectedVolume = value),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _canSubmit ? _submit : null,
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: const Color(0xFFF0F0F0),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  tr(context, 'Thêm hồ sơ doanh nghiệp miễn phí', 'Add free business profile'),
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
