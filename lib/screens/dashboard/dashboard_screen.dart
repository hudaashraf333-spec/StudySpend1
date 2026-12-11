import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_colors.dart';
import '../../core/app_strings.dart';
import '../../state/finance_controller.dart';

/// Placeholder screen — to be implemented by Member 3
/// (Branch: feature/dashboard-insights-notifications).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final controller = context.watch<FinanceController>();
    final summary = controller.dashboardSummary();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: AppColors.balanceGradient,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.totalBalance,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                strings.money(summary.balanceCents),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.memberPlaceholderTitle(3),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Text(
                  strings.isArabic
                      ? 'مسؤولية العضو 3: كروت الدخل والمصروف، الميزانية الشهرية، رسم الإنفاق لآخر 6 شهور، أحدث المعاملات، والبيانات التجريبية.'
                      : 'Member 3 scope: income/expense cards, monthly budget tracker, 6-month chart, recent transactions, and demo data.',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
