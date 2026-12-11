import 'package:flutter/material.dart';

import '../../core/app_strings.dart';

/// Placeholder screen — to be implemented by Member 4
/// (Branch: feature/ai-and-build).
class AiQuickAddScreen extends StatelessWidget {
  const AiQuickAddScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  strings.memberPlaceholderTitle(4),
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  strings.isArabic
                      ? 'مسؤولية العضو 4: الإضافة الذكية بالنص، التسجيل الصوتي (speech_to_text)، وتصوير الفواتير (Gemini Vision) عبر الـ Proxy.'
                      : 'Member 4 scope: AI Quick Add via text, voice (speech_to_text), and receipt scanning (Gemini Vision) through the proxy.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
