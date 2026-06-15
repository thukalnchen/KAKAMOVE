import 'package:flutter/material.dart';
import '../models/chat_model.dart';
import '../services/chat_service.dart';

/// Chat Provider - State management for AI Chatbot
class ChatProvider with ChangeNotifier {
  final ChatService _chatService = ChatService();

  // State
  List<ChatMessage> _messages = [];
  List<ChatSuggestion> _suggestions = [];
  ChatSession? _currentSession;
  bool _isLoading = false;
  bool _isSending = false;
  String? _error;
  bool _disposed = false;

  // Getters
  List<ChatMessage> get messages => _messages;
  List<ChatSuggestion> get suggestions => _suggestions;
  ChatSession? get currentSession => _currentSession;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  String? get error => _error;
  bool get hasMessages => _messages.isNotEmpty;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _safeNotifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  /// Initialize chat - get/create session and load history
  Future<void> initializeChat({
    required String token,
    Map<String, dynamic>? context,
    String language = 'vi',
  }) async {
    _isLoading = true;
    _error = null;
    _safeNotifyListeners();

    try {
      // Get or create session
      final sessionResult = await _chatService.getOrCreateSession(
        token: token,
        context: context,
      );

      if (sessionResult['success']) {
        _currentSession = sessionResult['session'];

        // Load chat history
        final historyResult = await _chatService.getChatHistory(
          token: token,
          sessionId: _currentSession!.id,
        );

        if (historyResult['success']) {
          _messages = historyResult['messages'];
        }

        // Get suggestions
        final suggestionsResult = await _chatService.getQuickSuggestions(
          token: token,
          context: context,
          language: language,
        );

        if (suggestionsResult['success']) {
          _suggestions = suggestionsResult['suggestions'];
        }

        // Add welcome message if new session
        if (sessionResult['isNew'] == true && _messages.isEmpty) {
          _addWelcomeMessage(language);
        }
      } else {
        _error = sessionResult['message'];
      }
    } catch (e) {
      _error = 'Failed to initialize chat: $e';
    }

    _isLoading = false;
    _safeNotifyListeners();
  }

  /// Send message to AI
  Future<bool> sendMessage({
    required String token,
    required String message,
    String language = 'vi',
  }) async {
    if (message.trim().isEmpty) return false;

    print('💬 ChatProvider: Sending message: $message');

    _isSending = true;
    _error = null;
    _safeNotifyListeners();

    // Add user message immediately for better UX
    final userMessage = ChatMessage(
      senderType: 'user',
      message: message.trim(),
      createdAt: DateTime.now(),
    );
    _messages.add(userMessage);
    _safeNotifyListeners();

    try {
      final result = await _chatService.sendMessage(
        token: token,
        message: message.trim(),
        sessionId: _currentSession?.id,
        language: language,
      );

      print('💬 ChatProvider: Result success: ${result['success']}');

      if (result['success']) {
        final data = result['data'];

        // Update session ID if needed
        if (_currentSession == null && data['sessionId'] != null) {
          _currentSession = ChatSession(
            id: data['sessionId'],
            userId: 0,
            startedAt: DateTime.now(),
          );
        }

        // Add AI response
        final aiMessage = ChatMessage(
          sessionId: data['sessionId'],
          senderType: 'ai',
          message: data['message'] ?? '',
          metadata: {
            'intent': data['intent'],
            'quickActions': data['quickActions'],
            'orderData': data['orderData'],
            'source': data['source'],
          },
          createdAt: DateTime.now(),
        );
        _messages.add(aiMessage);

        _isSending = false;
        _safeNotifyListeners();
        return true;
      } else {
        _error = result['message'];
        print('❌ ChatProvider: Error - $_error');
        // Add error message as AI response instead of removing user message
        final errorMessage = ChatMessage(
          senderType: 'ai',
          message: '❌ Xin lỗi, đã có lỗi xảy ra: $_error\n\nVui lòng thử lại sau.',
          createdAt: DateTime.now(),
        );
        _messages.add(errorMessage);
        _isSending = false;
        _safeNotifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Failed to send message: $e';
      print('❌ ChatProvider: Exception - $_error');
      // Add error message as AI response
      final errorMessage = ChatMessage(
        senderType: 'ai',
        message: '❌ Không thể kết nối đến server.\n\nVui lòng kiểm tra kết nối mạng và thử lại.',
        createdAt: DateTime.now(),
      );
      _messages.add(errorMessage);
      _isSending = false;
      _safeNotifyListeners();
      return false;
    }
  }

  /// Clear chat history and start fresh
  Future<bool> clearChat({required String token}) async {
    _isLoading = true;
    _safeNotifyListeners();

    try {
      final result = await _chatService.clearHistory(
        token: token,
        sessionId: _currentSession?.id,
      );

      if (result['success']) {
        _messages.clear();
        _currentSession = null;
        _isLoading = false;
        _safeNotifyListeners();
        return true;
      } else {
        _error = result['message'];
        _isLoading = false;
        _safeNotifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Failed to clear chat: $e';
      _isLoading = false;
      _safeNotifyListeners();
      return false;
    }
  }

  /// Refresh suggestions based on new context
  Future<void> refreshSuggestions({
    required String token,
    Map<String, dynamic>? context,
    String language = 'vi',
  }) async {
    try {
      final result = await _chatService.getQuickSuggestions(
        token: token,
        context: context,
        language: language,
      );

      if (result['success']) {
        _suggestions = result['suggestions'];
        _safeNotifyListeners();
      }
    } catch (e) {
      print('Failed to refresh suggestions: $e');
    }
  }

  /// Add welcome message
  void _addWelcomeMessage(String language) {
    final isVi = language == 'vi';
    final welcomeMessage = ChatMessage(
      senderType: 'ai',
      message: isVi
          ? 'Xin chào! 👋 Tôi là trợ lý AI của Lalamove.\n\nTôi có thể giúp bạn:\n• 📦 Tra cứu đơn hàng\n• 💰 Tính giá giao hàng\n• 🚚 Thông tin dịch vụ\n• 🔔 Hỗ trợ khiếu nại\n\nBạn cần hỗ trợ gì hôm nay?'
          : 'Hello! 👋 I\'m Lalamove\'s AI assistant.\n\nI can help you with:\n• 📦 Order tracking\n• 💰 Price estimation\n• 🚚 Service information\n• 🔔 Complaint support\n\nHow can I help you today?',
      metadata: {
        'quickActions': [
          {'label': isVi ? '📦 Tra cứu đơn' : '📦 Track Order', 'action': 'track_order'},
          {'label': isVi ? '💰 Tính giá' : '💰 Get Quote', 'action': 'get_quote'},
          {'label': isVi ? '🚚 Tạo đơn' : '🚚 Create Order', 'action': 'create_order'},
        ],
      },
      createdAt: DateTime.now(),
    );
    _messages.add(welcomeMessage);
  }

  /// Add a local message (for typing indicator, etc.)
  void addTypingIndicator() {
    // This is handled in UI with isSending state
  }

  /// Clear error
  void clearError() {
    _error = null;
    _safeNotifyListeners();
  }

  /// Reset state
  void reset() {
    _messages.clear();
    _suggestions.clear();
    _currentSession = null;
    _isLoading = false;
    _isSending = false;
    _error = null;
    _safeNotifyListeners();
  }
}
