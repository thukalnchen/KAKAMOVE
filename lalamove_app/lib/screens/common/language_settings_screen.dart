import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/constants.dart';
import '../../l10n/app_localizations.dart';

/// 🌐 Màn hình cài đặt ngôn ngữ
/// 
/// Cho phép người dùng chọn ngôn ngữ hiển thị của ứng dụng
class LanguageSettingsScreen extends StatelessWidget {
  const LanguageSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.selectLanguage),
        elevation: 0,
      ),
      body: Consumer<LanguageProvider>(
        builder: (context, languageProvider, child) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.language,
                      size: 48,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      l10n.language,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.selectLanguage,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Language List
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: languageProvider.languageOptions.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final option = languageProvider.languageOptions[index];
                    return _LanguageCard(
                      option: option,
                      onTap: () => _onLanguageSelected(context, option.code),
                    );
                  },
                ),
              ),
              
              // Footer info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Text(
                  _getFooterText(context),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
  
  String _getFooterText(BuildContext context) {
    final isVi = context.watch<LanguageProvider>().isVietnamese;
    return isVi 
        ? 'Ngôn ngữ sẽ được áp dụng cho toàn bộ ứng dụng'
        : 'Language will be applied to the entire app';
  }
  
  void _onLanguageSelected(BuildContext context, String languageCode) async {
    final languageProvider = context.read<LanguageProvider>();
    await languageProvider.setLanguage(languageCode);
    
    // Show confirmation
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text(
                languageCode == 'vi' 
                    ? 'Đã chuyển sang Tiếng Việt' 
                    : 'Switched to English',
              ),
            ],
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

/// Widget card cho mỗi ngôn ngữ
class _LanguageCard extends StatelessWidget {
  final LanguageOption option;
  final VoidCallback onTap;
  
  const _LanguageCard({
    required this.option,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        color: option.isSelected 
            ? AppColors.primary.withOpacity(0.1) 
            : AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: option.isSelected ? AppColors.primary : AppColors.greyLight,
          width: option.isSelected ? 2 : 1,
        ),
        boxShadow: option.isSelected 
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Flag
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      option.flag,
                      style: const TextStyle(fontSize: 28),
                    ),
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Name
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: option.isSelected 
                              ? FontWeight.bold 
                              : FontWeight.w500,
                          color: option.isSelected 
                              ? AppColors.primary 
                              : AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        option.code.toUpperCase(),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Check icon
                if (option.isSelected)
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 18,
                    ),
                  )
                else
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.greyLight, width: 2),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget để hiển thị nhanh chọn ngôn ngữ (dùng trong Settings)
class LanguageQuickSelector extends StatelessWidget {
  const LanguageQuickSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    
    return Consumer<LanguageProvider>(
      builder: (context, provider, child) {
        return ListTile(
          leading: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                provider.currentLanguageFlag,
                style: const TextStyle(fontSize: 20),
              ),
            ),
          ),
          title: Text(l10n.language),
          subtitle: Text(provider.currentLanguageName),
          trailing: const Icon(Icons.chevron_right),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const LanguageSettingsScreen(),
              ),
            );
          },
        );
      },
    );
  }
}

/// Widget toggle nhanh ngôn ngữ (dùng trong AppBar hoặc drawer)
class LanguageToggleButton extends StatelessWidget {
  final bool showLabel;
  
  const LanguageToggleButton({super.key, this.showLabel = false});

  @override
  Widget build(BuildContext context) {
    return Consumer<LanguageProvider>(
      builder: (context, provider, child) {
        return InkWell(
          onTap: () => provider.toggleLanguage(),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  provider.currentLanguageFlag,
                  style: const TextStyle(fontSize: 18),
                ),
                if (showLabel) ...[
                  const SizedBox(width: 6),
                  Text(
                    provider.languageCode.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
