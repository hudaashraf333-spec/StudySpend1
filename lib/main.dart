import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/app_settings.dart';
import 'data/app_database.dart';
import 'data/transaction_repository.dart';
import 'state/finance_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = TransactionRepository(database: AppDatabase.instance);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<FinanceController>(
          create: (_) => FinanceController(repository: repository)..load(),
        ),
        ChangeNotifierProvider<AppSettings>(
          create: (_) => AppSettings(),
        ),
      ],
      child: const SmartSpendApp(),
    ),
  );
}
