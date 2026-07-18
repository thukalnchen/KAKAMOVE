import 'package:flutter/material.dart';

import '../../../services/favorite_driver_store.dart';
import '../../../utils/constants.dart';
import '../../../utils/tr.dart';

/// Màn hình "Tài xế yêu thích" mở từ Drawer.
class FavoriteDriversScreen extends StatefulWidget {
  const FavoriteDriversScreen({super.key});

  @override
  State<FavoriteDriversScreen> createState() => _FavoriteDriversScreenState();
}

class _FavoriteDriversScreenState extends State<FavoriteDriversScreen> {
  void _showInfoDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(tr(dialogContext, 'Tài xế yêu thích', 'Favorite drivers')),
        content: Text(
          tr(
            dialogContext,
            'Thêm số điện thoại tài xế bạn tin tưởng vào danh sách yêu thích '
            'để dễ dàng ưu tiên chọn họ cho những chuyến đi sau.',
            'Add phone numbers of drivers you trust to your favorites list '
            'so you can easily prefer them for future trips.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(tr(dialogContext, 'Đã hiểu', 'Got it')),
          ),
        ],
      ),
    );
  }

  Future<void> _openAddDriverSheet() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const _AddFavoriteDriverSheet(),
    );

    if (added == true && mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(tr(context, 'Đã thêm vào tài xế yêu thích', 'Added to favorite drivers')),
        ),
      );
    }
  }

  void _removeDriver(String phone) {
    setState(() => FavoriteDriverStore.remove(phone));
  }

  @override
  Widget build(BuildContext context) {
    final favorites = FavoriteDriverStore.all;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.dark,
        centerTitle: true,
        title: Text(
          tr(context, 'Tài xế yêu thích', 'Favorite drivers'),
          style: const TextStyle(
            color: AppColors.dark,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: AppColors.grey),
            onPressed: _showInfoDialog,
          ),
        ],
      ),
      body: favorites.isEmpty
          ? _buildEmptyState()
          : _buildFavoritesList(favorites),
      floatingActionButton: favorites.isEmpty
          ? null
          : FloatingActionButton(
              backgroundColor: AppColors.primary,
              onPressed: _openAddDriverSheet,
              child: const Icon(Icons.add, color: Colors.white),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Align(
      // Số âm càng lớn thì cụm càng được đưa lên cao.
      alignment: const Alignment(0, -0.42),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildIllustration(),
          const SizedBox(height: 28),

          Text(
            tr(context, 'Bạn chưa thêm tài xế yêu thích nào', 'You have not added any favorite drivers yet'),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              fontWeight: FontWeight.w400,
            ),
          ),

          const SizedBox(height: 18),

          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: _openAddDriverSheet,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0D7),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                tr(context, 'Thêm tài xế yêu\nthích của bạn', 'Add your favorite\ndriver'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                  fontSize: 16,
                  height: 1.25,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIllustration() {
    return Transform.translate(
      offset: const Offset(10, 0), // âm = sang trái
      child: Image.asset(
        'assets/images/vehicles/favorite_driver_empty.png',
        width: 145,
        height: 175,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildFavoritesList(List<FavoriteDriverEntry> favorites) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: favorites.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final entry = favorites[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.grey[300],
            child: Icon(Icons.person, color: Colors.grey[600]),
          ),
          title: Text(
            '+84 ${entry.phone}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.favorite, color: AppColors.primary),
            onPressed: () => _removeDriver(entry.phone),
          ),
        );
      },
    );
  }
}

class _AddFavoriteDriverSheet extends StatefulWidget {
  const _AddFavoriteDriverSheet();

  @override
  State<_AddFavoriteDriverSheet> createState() =>
      _AddFavoriteDriverSheetState();
}

class _AddFavoriteDriverSheetState extends State<_AddFavoriteDriverSheet> {
  final TextEditingController _phoneController = TextEditingController();
  bool get _canApply => _phoneController.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  void _apply() {
    if (!_canApply) return;
    FavoriteDriverStore.add(
      FavoriteDriverEntry(phone: _phoneController.text.trim()),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    const inputBorderColor = Color(0xFF4A4A4A);
    const lightGreyText = Color(0xFFA8A8A8);

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: const BorderSide(
        color: inputBorderColor,
        width: 1,
      ),
    );

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr(context, 'Thêm vào Tài xế yêu thích', 'Add to favorite drivers'),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.dark,
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: _phoneController,
            autofocus: true,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.dark,
              fontWeight: FontWeight.w400,
            ),
            onSubmitted: (_) {
              if (_canApply) {
                _apply();
              }
            },
            decoration: InputDecoration(
              hintText: '912 345 678',
              hintStyle: const TextStyle(
                color: Color(0xFF9E9E9E),
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),

              filled: true,
              fillColor: Colors.white,

              prefixIconConstraints: const BoxConstraints(
                minWidth: 0,
                minHeight: 0,
              ),
              prefixIcon: const Padding(
                padding: EdgeInsets.only(
                  left: 18,
                  right: 12,
                ),
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    '+84',
                    style: TextStyle(
                      fontSize: 15,
                      color: lightGreyText,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ),

              suffixIcon: const Icon(
                Icons.contact_page_outlined,
                color: Color(0xFF666666),
                size: 24,
              ),

              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 18,
              ),

              border: inputBorder,
              enabledBorder: inputBorder,

              // Viền đen khi đang nhập, không còn viền cam.
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(
                  color: inputBorderColor,
                  width: 1,
                ),
              ),

              disabledBorder: inputBorder,
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _canApply ? _apply : null,
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: const Color(0xFFF0F0F0),
                foregroundColor: Colors.white,
                disabledForegroundColor: const Color(0xFFA8A8A8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                tr(context, 'Áp dụng', 'Apply'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
