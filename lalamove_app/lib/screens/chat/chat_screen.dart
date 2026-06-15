import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/chat_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../../providers/language_provider.dart';
import '../../../models/chat_model.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/constants.dart';

/// AI Chat Screen - Customer support chatbot
class ChatScreen extends StatefulWidget {
  final Map<String, dynamic>? context;

  const ChatScreen({
    super.key,
    this.context,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeChat();
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _initializeChat() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    if (authProvider.token != null) {
      await chatProvider.initializeChat(
        token: authProvider.token!,
        context: widget.context,
        language: languageProvider.locale.languageCode,
      );
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 100), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> _sendMessage([String? overrideMessage]) async {
    final message = overrideMessage ?? _messageController.text.trim();
    if (message.isEmpty) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final chatProvider = Provider.of<ChatProvider>(context, listen: false);
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);

    if (authProvider.token == null) return;

    _messageController.clear();
    _focusNode.unfocus();

    await chatProvider.sendMessage(
      token: authProvider.token!,
      message: message,
      language: languageProvider.locale.languageCode,
    );

    _scrollToBottom();
  }

  Future<void> _clearChat() async {
    final l10n = AppLocalizations.of(context);
    final isVi = l10n?.isVietnamese ?? true;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isVi ? 'Xóa lịch sử chat' : 'Clear Chat History'),
        content: Text(isVi
            ? 'Bạn có chắc muốn xóa toàn bộ lịch sử trò chuyện?'
            : 'Are you sure you want to clear all chat history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(isVi ? 'Hủy' : 'Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(isVi ? 'Xóa' : 'Clear'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final chatProvider = Provider.of<ChatProvider>(context, listen: false);

      if (authProvider.token != null) {
        await chatProvider.clearChat(token: authProvider.token!);
        await _initializeChat();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isVi = l10n?.isVietnamese ?? true;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.smart_toy,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isVi ? 'Trợ lý AI' : 'AI Assistant',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    isVi ? 'Luôn sẵn sàng hỗ trợ' : 'Always ready to help',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: _clearChat,
            tooltip: isVi ? 'Xóa lịch sử' : 'Clear history',
          ),
        ],
      ),
      body: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          if (chatProvider.isLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading...'),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Chat messages
              Expanded(
                child: chatProvider.messages.isEmpty
                    ? _buildEmptyState(isVi)
                    : _buildMessageList(chatProvider),
              ),

              // Quick suggestions
              if (chatProvider.suggestions.isNotEmpty &&
                  chatProvider.messages.length <= 1)
                _buildSuggestions(chatProvider),

              // Input area
              _buildInputArea(chatProvider, isVi),
            ],
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(bool isVi) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.chat_bubble_outline,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            isVi ? 'Bắt đầu trò chuyện' : 'Start a conversation',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isVi
                ? 'Nhập tin nhắn để bắt đầu'
                : 'Type a message to get started',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageList(ChatProvider chatProvider) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: chatProvider.messages.length + (chatProvider.isSending ? 1 : 0),
      itemBuilder: (context, index) {
        // Show typing indicator at the end
        if (index == chatProvider.messages.length && chatProvider.isSending) {
          return _buildTypingIndicator();
        }

        final message = chatProvider.messages[index];
        return _buildMessageBubble(message);
      },
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.isUser;
    final isVi = AppLocalizations.of(context)?.isVietnamese ?? true;

    return Padding(
      padding: EdgeInsets.only(
        bottom: 12,
        left: isUser ? 48 : 0,
        right: isUser ? 0 : 48,
      ),
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          // Sender label
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 4, right: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isUser) ...[
                  const Icon(
                    Icons.smart_toy,
                    size: 14,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 4),
                ],
                Text(
                  isUser
                      ? (isVi ? 'Bạn' : 'You')
                      : (isVi ? 'Trợ lý AI' : 'AI Assistant'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isUser ? AppColors.primary : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),

          // Message bubble
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isUser ? AppColors.primary : Colors.grey[100],
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(16),
                topRight: const Radius.circular(16),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message.message,
                  style: TextStyle(
                    fontSize: 14,
                    color: isUser ? Colors.white : Colors.black87,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(message.createdAt),
                  style: TextStyle(
                    fontSize: 10,
                    color: isUser ? Colors.white70 : Colors.grey[500],
                  ),
                ),
              ],
            ),
          ),

          // Quick actions (for AI messages)
          if (!isUser && message.quickActions.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: message.quickActions.map((action) {
                  return ActionChip(
                    label: Text(
                      action.label,
                      style: const TextStyle(fontSize: 12),
                    ),
                    onPressed: () => _handleQuickAction(action),
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, right: 48),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDot(0),
                const SizedBox(width: 4),
                _buildDot(1),
                const SizedBox(width: 4),
                _buildDot(2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + (index * 200)),
      builder: (context, value, child) {
        return Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.3 + (value * 0.4)),
            shape: BoxShape.circle,
          ),
        );
      },
    );
  }

  Widget _buildSuggestions(ChatProvider chatProvider) {
    final isVi = AppLocalizations.of(context)?.isVietnamese ?? true;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isVi ? 'Gợi ý nhanh:' : 'Quick suggestions:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: chatProvider.suggestions.map((suggestion) {
              return ActionChip(
                label: Text(
                  suggestion.label,
                  style: const TextStyle(fontSize: 13),
                ),
                onPressed: () => _sendMessage(suggestion.query),
                backgroundColor: Colors.white,
                side: BorderSide(color: AppColors.primary.withOpacity(0.3)),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea(ChatProvider chatProvider, bool isVi) {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 8,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: isVi ? 'Nhập tin nhắn...' : 'Type a message...',
                hintStyle: TextStyle(color: Colors.grey[400]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.grey[100],
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 4,
              minLines: 1,
              onSubmitted: (_) => _sendMessage(),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: chatProvider.isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.send, color: Colors.white),
              onPressed: chatProvider.isSending ? null : () => _sendMessage(),
            ),
          ),
        ],
      ),
    );
  }

  void _handleQuickAction(QuickAction action) {
    switch (action.action) {
      case 'track_order':
        _sendMessage(
            AppLocalizations.of(context)?.isVietnamese == true
                ? 'Tra cứu đơn hàng của tôi'
                : 'Track my order');
        break;
      case 'get_quote':
        _sendMessage(
            AppLocalizations.of(context)?.isVietnamese == true
                ? 'Giá giao hàng bao nhiêu?'
                : 'How much for delivery?');
        break;
      case 'create_order':
        Navigator.pop(context);
        // Navigate to create order screen
        Navigator.pushNamed(context, '/create-order');
        break;
      case 'view_map':
        Navigator.pop(context);
        Navigator.pushNamed(context, '/tracking');
        break;
      case 'complaint':
      case 'create_complaint':
        Navigator.pop(context);
        Navigator.pushNamed(context, '/complaints');
        break;
      case 'contact_support':
      case 'call_hotline':
        _sendMessage(
            AppLocalizations.of(context)?.isVietnamese == true
                ? 'Tôi muốn liên hệ hỗ trợ'
                : 'I want to contact support');
        break;
      default:
        if (action.query != null) {
          _sendMessage(action.query!);
        }
    }
  }

  String _formatTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } else if (difference.inDays < 7) {
      final isVi = AppLocalizations.of(context)?.isVietnamese ?? true;
      return isVi ? '${difference.inDays} ngày trước' : '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}';
    }
  }
}
