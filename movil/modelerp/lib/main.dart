import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'theme/app_theme.dart';
import 'models/chat_message.dart';
import 'widgets/user_message_bubble.dart';
import 'widgets/ai_action_bubble.dart';
import 'widgets/suggested_prompts.dart';
import 'widgets/chat_input.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Asistente IA',
      theme: AppTheme.darkTheme,
      home: const ChatScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();

  final List<String> _suggestedPrompts = [
    "Registrar cliente nombre Maria apellido Lopez",
    "Crear producto azucar precio Bs 20",
    "Actualizar precio del arroz a Bs 15",
    "Listar todas las compras",
    "Registrar cliente Juan Lopez y crear producto pan a 5 Bs",
  ];

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleSend(String text) {
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
    });
    _scrollToBottom();
    _simulateAiResponse(text);
  }

  void _simulateAiResponse(String text) async {
    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:5000/api/chat'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'prompt': text}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List<dynamic> resultados = data['resultados'] ?? [];
        
        List<AiAction> aiActions = [];
        for (var res in resultados) {
          if (res is Map<String, dynamic>) {
            if (res.containsKey('error')) {
               aiActions.add(AiAction(
                tool: "error",
                action: "parseo",
                payload: {"mensaje": res['error'].toString(), "raw": res['raw']?.toString() ?? ""},
              ));
            } else {
              aiActions.add(AiAction(
                tool: res['tool']?.toString() ?? "desconocido",
                action: res['action']?.toString() ?? "desconocido",
                payload: res['payload'] is Map ? Map<String, dynamic>.from(res['payload']) : {},
              ));
            }
          }
        }
        
        if (mounted) {
          setState(() {
            _messages.add(ChatMessage(text: "", isUser: false, actions: aiActions));
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _messages.add(ChatMessage(text: "", isUser: false, actions: [
              AiAction(tool: "error", action: "http", payload: {"codigo": response.statusCode.toString()})
            ]));
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(ChatMessage(text: "", isUser: false, actions: [
              AiAction(tool: "error", action: "red", payload: {"mensaje": "No se pudo conectar al servidor. ¿Está corriendo api.py?", "detalle": e.toString()})
          ]));
        });
      }
    }
    _scrollToBottom();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('🤖 Asistente IA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green, width: 1),
              ),
              child: const Row(
                children: [
                  Icon(Icons.circle, color: Colors.green, size: 8),
                  SizedBox(width: 4),
                  Text('Online', style: TextStyle(color: Colors.green, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              setState(() {
                _messages.clear();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final message = _messages[index];
                if (message.isUser) {
                  return UserMessageBubble(text: message.text);
                } else {
                  return AiActionBubble(actions: message.actions ?? []);
                }
              },
            ),
          ),
          SuggestedPrompts(
            prompts: _suggestedPrompts,
            onPromptSelected: _handleSend,
          ),
          const SizedBox(height: 8),
          ChatInput(onSend: _handleSend),
        ],
      ),
    );
  }
}
