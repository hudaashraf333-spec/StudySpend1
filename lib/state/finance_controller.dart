import 'package:flutter/foundation.dart';

import '../data/transaction_repository.dart';
import '../models/finance_summary.dart';
import '../models/transaction_record.dart';
import '../utils/finance_calculator.dart';

/// Loads transactions and local budget settings, notifying the UI on changes.
class FinanceController extends ChangeNotifier {
  FinanceController({required TransactionRepository repository})
      : _repository = repository;

  final TransactionRepository _repository;

  List<TransactionRecord> _transactions = const <TransactionRecord>[];
  int? _monthlyBudgetCents;
  bool _isLoading = true;
  bool _hasLoaded = false;
  String? _error;

  List<TransactionRecord> get transactions => _transactions;
  int? get monthlyBudgetCents => _monthlyBudgetCents;
  bool get isLoading => _isLoading;
  bool get hasLoaded => _hasLoaded;
  bool get isEmpty => _transactions.isEmpty;
  String? get error => _error;

  DashboardSummary dashboardSummary([DateTime? now]) =>
      FinanceCalculator.dashboard(_transactions, now ?? DateTime.now());

  InsightsSummary insightsSummary([DateTime? now]) =>
      FinanceCalculator.insights(_transactions, now ?? DateTime.now());

  BudgetStatus budgetStatus([DateTime? now]) => FinanceCalculator.budgetStatus(
        _transactions,
        now ?? DateTime.now(),
        monthlyLimitCents: _monthlyBudgetCents,
      );

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _reload();
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      _hasLoaded = true;
      notifyListeners();
    }
  }

  Future<void> refresh() => load();

  Future<void> add(TransactionRecord record) async {
    await _repository.insert(record);
    await _reloadAndNotify();
  }

  Future<void> addBatch(List<TransactionRecord> records) async {
    await _repository.insertBatch(records);
    await _reloadAndNotify();
  }

  Future<void> update(TransactionRecord record) async {
    await _repository.update(record);
    await _reloadAndNotify();
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    await _reloadAndNotify();
  }

  Future<void> setMonthlyBudget(int? cents) async {
    await _repository.setMonthlyBudgetCents(cents);
    _monthlyBudgetCents = (cents != null && cents > 0) ? cents : null;
    notifyListeners();
  }

  Future<void> _reloadAndNotify() async {
    await _reload();
    _error = null;
    notifyListeners();
  }

  Future<void> _reload() async {
    final items = await _repository.getAll();
    final budget = await _repository.getMonthlyBudgetCents();
    _transactions = List<TransactionRecord>.unmodifiable(items);
    _monthlyBudgetCents = budget;
  }
}
