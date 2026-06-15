import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';
import '../models/chat_model.dart';

/// Chat Service - Handles API calls for AI Chatbot
class ChatService {
  final String baseUrl = AppConfig.apiBaseUrl;

  /// Send message and get AI response
  Future<Map<String, dynamic>> sendMessage({
    required String token,
    required String message,
    int? sessionId,
    String language = 'vi',
  }) async {
    try {
      print('📤 ChatService: Sending message to $baseUrl/chat/message');
      print('📤 ChatService: Token length: ${token.length}');
      
      final response = await http.post(
        Uri.parse('$baseUrl/chat/message'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'message': message,
          'sessionId': sessionId,
          'language': language,
        }),
      );

      print('📥 ChatService: Response status: ${response.statusCode}');
      print('📥 ChatService: Response body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        return {
          'success': true,
          'data': data['data'],
        };
      } else {
        print('❌ ChatService: Error - ${data['message']}');
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to send message (Status: ${response.statusCode})',
        };
      }
    } catch (e) {
      print('❌ ChatService: Exception - $e');
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  /// Get or create chat session
  Future<Map<String, dynamic>> getOrCreateSession({
    required String token,
    Map<String, dynamic>? context,
  }) async {
    try {
      String url = '$baseUrl/chat/session';
      if (context != null) {
        url += '?context=${Uri.encodeComponent(jsonEncode(context))}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if ((response.statusCode == 200 || response.statusCode == 201) && 
          data['status'] == 'success') {
        return {
          'success': true,
          'session': ChatSession.fromJson(data['data']['session']),
          'isNew': data['data']['isNew'] ?? false,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get session',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  /// Get chat history
  Future<Map<String, dynamic>> getChatHistory({
    required String token,
    int? sessionId,
    int limit = 50,
  }) async {
    try {
      String url = '$baseUrl/chat/history?limit=$limit';
      if (sessionId != null) {
        url += '&sessionId=$sessionId';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        final messages = (data['data']['messages'] as List)
            .map((e) => ChatMessage.fromJson(e))
            .toList();
        return {
          'success': true,
          'messages': messages,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get chat history',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  /// Clear chat history
  Future<Map<String, dynamic>> clearHistory({
    required String token,
    int? sessionId,
  }) async {
    try {
      String url = '$baseUrl/chat/history';
      if (sessionId != null) {
        url += '?sessionId=$sessionId';
      }

      final response = await http.delete(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        return {'success': true};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to clear history',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }

  /// Get quick suggestions based on context
  Future<Map<String, dynamic>> getQuickSuggestions({
    required String token,
    Map<String, dynamic>? context,
    String language = 'vi',
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/chat/suggestions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'context': context,
          'language': language,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success') {
        final suggestions = (data['data']['suggestions'] as List)
            .map((e) => ChatSuggestion.fromJson(e))
            .toList();
        return {
          'success': true,
          'suggestions': suggestions,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to get suggestions',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: ${e.toString()}',
      };
    }
  }
}
