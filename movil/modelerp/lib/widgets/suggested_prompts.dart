import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class SuggestedPrompts extends StatelessWidget {
  final List<String> prompts;
  final Function(String) onPromptSelected;

  const SuggestedPrompts({
    super.key,
    required this.prompts,
    required this.onPromptSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: prompts.length,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ActionChip(
              label: Text(
                prompts[index],
                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
              ),
              backgroundColor: AppTheme.darkSurface,
              side: const BorderSide(color: AppTheme.darkBorder),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onPressed: () => onPromptSelected(prompts[index]),
            ),
          );
        },
      ),
    );
  }
}
