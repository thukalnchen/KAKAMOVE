/// Chat Model for AI Chatbot
/// Contains ChatMessage, ChatSession, and QuickAction models

class ChatMessage {
  final int? id;
  final int? sessionId;
  final String senderType; // 'user', 'ai', 'support'
  final String message;
  final Map<String, dynamic>? metadata;
  final DateTime createdAt;

  ChatMessage({
    this.id,
    this.sessionId,
    required this.senderType,
    required this.message,
    this.metadata,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'],
      sessionId: json['session_id'],
      senderType: json['sender_type'] ?? 'ai',
      message: json['message'] ?? '',
      metadata: json['metadata'] is String 
          ? null 
          : json['metadata'] as Map<String, dynamic>?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'session_id': sessionId,
      'sender_type': senderType,
      'message': message,
      'metadata': metadata,
      'created_at': createdAt.toIso8601String(),
    };
  }

  bool get isUser => senderType == 'user';
  bool get isAI => senderType == 'ai';
  bool get isSupport => senderType == 'support';

  // Get quick actions from metadata
  List<QuickAction> get quickActions {
    if (metadata == null || metadata!['quickActions'] == null) return [];
    return (metadata!['quickActions'] as List)
        .map((e) => QuickAction.fromJson(e))
        .toList();
  }

  // Get intent info from metadata
  ChatIntent? get intent {
    if (metadata == null || metadata!['intent'] == null) return null;
    return ChatIntent.fromJson(metadata!['intent']);
  }
}

class ChatSession {
  final int id;
  final int userId;
  final DateTime startedAt;
  final DateTime? endedAt;
  final Map<String, dynamic>? context;
  final String status; // 'active', 'closed', 'transferred'

  ChatSession({
    required this.id,
    required this.userId,
    required this.startedAt,
    this.endedAt,
    this.context,
    this.status = 'active',
  });

  factory ChatSession.fromJson(Map<String, dynamic> json) {
    return ChatSession(
      id: json['id'],
      userId: json['user_id'],
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'])
          : DateTime.now(),
      endedAt: json['ended_at'] != null
          ? DateTime.parse(json['ended_at'])
          : null,
      context: json['context'] is String
          ? null
          : json['context'] as Map<String, dynamic>?,
      status: json['status'] ?? 'active',
    );
  }

  bool get isActive => status == 'active';
}

class QuickAction {
  final String label;
  final String action;
  final String? query;

  QuickAction({
    required this.label,
    required this.action,
    this.query,
  });

  factory QuickAction.fromJson(Map<String, dynamic> json) {
    return QuickAction(
      label: json['label'] ?? '',
      action: json['action'] ?? '',
      query: json['query'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'action': action,
      'query': query,
    };
  }
}

class ChatIntent {
  final String intent;
  final String? orderCode;
  final double confidence;

  ChatIntent({
    required this.intent,
    this.orderCode,
    this.confidence = 0.5,
  });

  factory ChatIntent.fromJson(Map<String, dynamic> json) {
    return ChatIntent(
      intent: json['intent'] ?? 'general',
      orderCode: json['orderCode'],
      confidence: (json['confidence'] ?? 0.5).toDouble(),
    );
  }
}

class ChatSuggestion {
  final String label;
  final String query;

  ChatSuggestion({
    required this.label,
    required this.query,
  });

  factory ChatSuggestion.fromJson(Map<String, dynamic> json) {
    return ChatSuggestion(
      label: json['label'] ?? '',
      query: json['query'] ?? '',
    );
  }
}
