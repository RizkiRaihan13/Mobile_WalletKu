import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../data/database/database_helper.dart';
import '../data/models/budget_model.dart';

class BudgetProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  String? _userId;
  BudgetModel? _currentBudget;
  bool _isLoading = false;

  String? get userId => _userId;
  BudgetModel? get currentBudget => _currentBudget;
  bool get isLoading => _isLoading;
  double get monthlyLimit => _currentBudget?.monthlyLimit ?? 0;

  BudgetProvider({String? userId}) {
    if (userId != null) {
      setUserId(userId);
    }
  }

  void setUserId(String? userId) {
    if (_userId == userId && _currentBudget != null) return;
    _userId = userId;
    if (_userId != null) {
      final now = DateTime.now();
      loadBudget(now.month, now.year);
    } else {
      _currentBudget = null;
      notifyListeners();
    }
  }

  Future<void> loadBudget(int month, int year) async {
    if (_userId == null) {
      _currentBudget = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _currentBudget = await _dbHelper.getBudget(_userId!, month, year);
    } catch (e) {
      debugPrint('Error loading budget: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setMonthlyLimit(double limit, {int? month, int? year}) async {
    if (_userId == null) return;

    final now = DateTime.now();
    final targetMonth = month ?? now.month;
    final targetYear = year ?? now.year;

    final budget = BudgetModel(
      id: _currentBudget?.id ?? const Uuid().v4(),
      userId: _userId!,
      month: targetMonth,
      year: targetYear,
      monthlyLimit: limit,
    );

    await _dbHelper.saveBudget(budget);
    _currentBudget = budget;
    notifyListeners();
  }

  double calculateRemaining(double totalExpense) {
    if (monthlyLimit <= 0) return 0;
    return (monthlyLimit - totalExpense).clamp(0, double.infinity);
  }

  double calculateUsagePercentage(double totalExpense) {
    if (monthlyLimit <= 0) return 0.0;
    return (totalExpense / monthlyLimit).clamp(0.0, 1.0);
  }

  bool isOverBudget(double totalExpense) {
    if (monthlyLimit <= 0) return false;
    return totalExpense > monthlyLimit;
  }

  bool isNearLimit(double totalExpense) {
    if (monthlyLimit <= 0) return false;
    final ratio = totalExpense / monthlyLimit;
    return ratio >= 0.8 && ratio < 1.0;
  }
}
