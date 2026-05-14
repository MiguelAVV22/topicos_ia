class AiAction {
  final String tool;
  final String action;
  final Map<String, dynamic> payload;

  AiAction({
    required this.tool,
    required this.action,
    required this.payload,
  });

  factory AiAction.fromJson(Map<String, dynamic> json) {
    return AiAction(
      tool: json['tool'] ?? '',
      action: json['action'] ?? '',
      payload: json['payload'] ?? {},
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final List<AiAction>? actions;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.actions,
  });
}
