import 'package:flutter/material.dart';

import '../../core/app_strings.dart';

/// Placeholder screen — to be implemented by Member 2
/// (Branch: feature/transactions-ui).
class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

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
                  Icons.receipt_long_rounded,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  strings.memberPlaceholderTitle(2),
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  strings.isArabic
                      ? 'مسؤولية العضو 2: قائمة المعاملات، البحث السريع، الفلاتر، شاشة الإضافة والتعديل، والحذف بالسحب.'
                      : 'Member 2 scope: transactions list, quick search, filters, add/edit form, and swipe-to-delete.',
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
