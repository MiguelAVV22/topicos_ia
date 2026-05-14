import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../theme/app_theme.dart';

class AiActionBubble extends StatelessWidget {
  final List<AiAction> actions;

  const AiActionBubble({super.key, required this.actions});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(top: 8, bottom: 8, left: 16, right: 50),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (actions.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
                child: Row(
                  children: [
                    const Icon(Icons.dashboard_customize_rounded, color: AppTheme.primaryPurple, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      '${actions.length} acciones detectadas',
                      style: const TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.darkBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: actions.asMap().entries.map((entry) {
                  int index = entry.key;
                  AiAction action = entry.value;
                  return _buildActionItem(action, index + 1, actions.length > 1);
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem(AiAction action, int number, bool showHeader) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader)
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryPurple,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$number',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Acción $number',
                  style: const TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppTheme.primaryPurple, size: 16),
                const SizedBox(width: 8),
                Text(
                  '${action.tool} → ${action.action}',
                  style: const TextStyle(color: AppTheme.primaryPurple, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                const Icon(Icons.copy, color: AppTheme.textSecondary, size: 16),
              ],
            ),
          ),
        if (showHeader)
          const Divider(color: AppTheme.darkBorder, height: 1),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildCodeLine('tool: ', '"${action.tool}"', Colors.lightBlueAccent),
              const SizedBox(height: 4),
              _buildCodeLine('action: ', '"${action.action}"', Colors.greenAccent),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.darkBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('payload:', style: TextStyle(color: AppTheme.textSecondary, fontFamily: 'monospace')),
                    const SizedBox(height: 8),
                    ...action.payload.entries.map((e) => Padding(
                          padding: const EdgeInsets.only(left: 16.0, bottom: 4.0),
                          child: _buildCodeLine('${e.key}: ', '"${e.value}"', Colors.orange[300]!),
                        )),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (number < actions.length)
          const Divider(color: AppTheme.darkBorder, height: 1),
      ],
    );
  }

  Widget _buildCodeLine(String key, String value, Color valueColor) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
        children: [
          TextSpan(text: key, style: const TextStyle(color: AppTheme.textSecondary)),
          TextSpan(text: value, style: TextStyle(color: valueColor)),
        ],
      ),
    );
  }
}
