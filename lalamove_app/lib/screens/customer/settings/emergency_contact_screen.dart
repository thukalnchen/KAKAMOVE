import 'package:flutter/material.dart';

import '../../../services/app_settings_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// "Liên hệ khẩn cấp" — lưu tạm trong bộ nhớ (chưa có API gửi SMS thật).
class EmergencyContactScreen extends StatefulWidget {
  const EmergencyContactScreen({super.key});

  @override
  State<EmergencyContactScreen> createState() => _EmergencyContactScreenState();
}

class _EmergencyContactScreenState extends State<EmergencyContactScreen> {
  Future<void> _openAddContactSheet() async {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 24,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr(context, 'Thêm liên hệ khẩn cấp', 'Add emergency contact'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                autofocus: true,
                onChanged: (_) => setSheetState(() {}),
                decoration: InputDecoration(
                  hintText: tr(context, 'Tên người thân', 'Contact name'),
                  hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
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
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                onChanged: (_) => setSheetState(() {}),
                decoration: InputDecoration(
                  hintText: '912 345 678',
                  hintStyle: const TextStyle(color: AppColors.grey, fontSize: 14),
                  prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(left: 14, right: 8),
                    child: Center(
                      widthFactor: 1,
                      child: Text('+84', style: TextStyle(color: AppColors.grey, fontSize: 14)),
                    ),
                  ),
                  suffixIcon: const Icon(Icons.contact_phone_outlined, color: AppColors.grey),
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
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: nameController.text.trim().isNotEmpty &&
                          phoneController.text.trim().isNotEmpty
                      ? () {
                          AppSettingsStore.emergencyContacts.add(
                            EmergencyContactEntry(
                              name: nameController.text.trim(),
                              phone: phoneController.text.trim(),
                            ),
                          );
                          Navigator.pop(sheetContext, true);
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColors.primary,
                    disabledBackgroundColor: const Color(0xFFF0F0F0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Lưu',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (added == true && mounted) setState(() {});
  }

  void _removeContact(int index) {
    setState(() => AppSettingsStore.emergencyContacts.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    final contacts = AppSettingsStore.emergencyContacts;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        centerTitle: true,
        title: contacts.isEmpty
            ? null
            : const Text(
                'Liên hệ khẩn cấp',
                style: TextStyle(color: AppColors.dark, fontWeight: FontWeight.w600, fontSize: 17),
              ),
      ),
      floatingActionButton: contacts.isEmpty
          ? null
          : FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: _openAddContactSheet,
              child: const Icon(Icons.add, color: Colors.white),
            ),
      body: contacts.isEmpty ? _buildEmptyState() : _buildContactList(contacts),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildIllustration(),
          const SizedBox(height: 28),
          const Text(
            'Tăng cường an toàn của bạn',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: AppColors.dark),
          ),
          const SizedBox(height: 12),
          Text(
            'Chọn người thân để nhận cảnh báo khẩn cấp kèm chi tiết liên hệ '
            'và vị trí phương tiện của bạn qua SMS',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.4),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _openAddContactSheet,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text(
                'Thêm liên hệ khẩn cấp',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactList(List<EmergencyContactEntry> contacts) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: contacts.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final entry = contacts[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.grey[300],
            child: Icon(Icons.person, color: Colors.grey[600]),
          ),
          title: Text(entry.name, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('+84 ${entry.phone}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            onPressed: () => _removeContact(index),
          ),
        );
      },
    );
  }

  Widget _buildIllustration() {
    return SizedBox(
      width: 150,
      height: 130,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: 96,
              height: 76,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE0B2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
              ),
              child: const Icon(Icons.inventory_2_outlined, color: AppColors.primary, size: 36),
            ),
          ),
          Positioned(
            left: 0,
            bottom: 4,
            child: Icon(Icons.two_wheeler, color: Colors.grey[500], size: 30),
          ),
          Positioned(
            right: 0,
            bottom: 4,
            child: Icon(Icons.directions_car, color: Colors.grey[500], size: 30),
          ),
          const Positioned(
            top: 0,
            child: Icon(Icons.security, color: AppColors.primary, size: 28),
          ),
        ],
      ),
    );
  }
}
