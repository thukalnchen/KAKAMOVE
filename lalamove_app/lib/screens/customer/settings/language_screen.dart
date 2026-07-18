import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/language_provider.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// Danh sách ngôn ngữ dạng flat-list, dùng trong "Cài đặt khác".
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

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
          tr(context, 'Ngôn ngữ', 'Language'),
          style: const TextStyle(color: AppColors.dark, fontWeight: FontWeight.w600, fontSize: 17),
        ),
      ),
      body: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return ListView(
            children: [
              const Divider(height: 1),
              _buildRow(
                context,
                title: 'English',
                subtitle: 'English',
                selected: languageProvider.languageCode == 'en',
                onTap: () => languageProvider.setLanguage('en'),
              ),
              const Divider(height: 1),
              _buildRow(
                context,
                title: 'Vietnamese',
                subtitle: 'Tiếng Việt',
                selected: languageProvider.languageCode == 'vi',
                onTap: () => languageProvider.setLanguage('vi'),
              ),
              const Divider(height: 1),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 16, color: AppColors.dark)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 13, color: AppColors.grey)),
                ],
              ),
            ),
            if (selected) const Icon(Icons.check, color: AppColors.primary),
          ],
        ),
      ),
    );
  }
}
