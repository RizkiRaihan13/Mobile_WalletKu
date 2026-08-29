import 'package:flutter/material.dart';
import '../data/database/database_helper.dart';
import '../data/models/transaction_model.dart';

enum PeriodFilter {
  today,
  thisWeek,
  thisMonth,
  thisYear,
  allTime,
  custom,
}

class TransactionProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  String? _userId;
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  // Filter state
  PeriodFilter _selectedPeriod = PeriodFilter.thisMonth;
  DateTimeRange? _customDateRange;
  TransactionType? _selectedTypeFilter;
  String? _selectedCategoryId;
  String _searchQuery = '';

  // Getters
  String? get userId => _userId;
  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;
  PeriodFilter get selectedPeriod => _selectedPeriod;
  DateTimeRange? get customDateRange => _customDateRange;
  TransactionType? get selectedTypeFilter => _selectedTypeFilter;
  String? get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;

  TransactionProvider({String? userId}) {
    if (userId != null) {
      setUserId(userId);
    }
  }

  void setUserId(String? userId) {
    if (_userId == userId && _transactions.isNotEmpty) return;
    _userId = userId;
    if (_userId != null) {
      fetchTransactions();
    } else {
      _transactions = [];
      notifyListeners();
    }
  }

  Future<void> fetchTransactions() async {
    if (_userId == null) {
      _transactions = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _transactions = await _dbHelper.getAllTransactions(_userId!);
    } catch (e) {
      debugPrint('Error fetching transactions: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Filter Setters
  void setPeriodFilter(PeriodFilter period, {DateTimeRange? customRange}) {
    _selectedPeriod = period;
    if (period == PeriodFilter.custom && customRange != null) {
      _customDateRange = customRange;
    }
    notifyListeners();
  }

  void setTypeFilter(TransactionType? type) {
    _selectedTypeFilter = type;
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void resetFilters() {
    _selectedPeriod = PeriodFilter.thisMonth;
    _customDateRange = null;
    _selectedTypeFilter = null;
    _selectedCategoryId = null;
    _searchQuery = '';
    notifyListeners();
  }

  // Date range calculation
  DateTimeRange getDateRangeForPeriod(PeriodFilter period) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    switch (period) {
      case PeriodFilter.today:
        return DateTimeRange(
          start: today,
          end: DateTime(now.year, now.month, now.day, 23, 59, 59),
        );
      case PeriodFilter.thisWeek:
        final firstDayOfWeek = today.subtract(Duration(days: today.weekday - 1));
        final lastDayOfWeek = firstDayOfWeek.add(const Duration(days: 6, hours: 23, minutes: 59, seconds: 59));
        return DateTimeRange(start: firstDayOfWeek, end: lastDayOfWeek);
      case PeriodFilter.thisMonth:
        final firstDayOfMonth = DateTime(now.year, now.month, 1);
        final lastDayOfMonth = DateTime(now.year, now.month + 1, 0, 23, 59, 59);
        return DateTimeRange(start: firstDayOfMonth, end: lastDayOfMonth);
      case PeriodFilter.thisYear:
        final firstDayOfYear = DateTime(now.year, 1, 1);
        final lastDayOfYear = DateTime(now.year, 12, 31, 23, 59, 59);
        return DateTimeRange(start: firstDayOfYear, end: lastDayOfYear);
      case PeriodFilter.allTime:
        return DateTimeRange(
          start: DateTime(2000, 1, 1),
          end: DateTime(now.year + 10, 12, 31, 23, 59, 59),
        );
      case PeriodFilter.custom:
        return _customDateRange ??
            DateTimeRange(
              start: DateTime(now.year, now.month, 1),
              end: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
            );
    }
  }

  // Filtered transactions
  List<TransactionModel> get filteredTransactions {
    final range = getDateRangeForPeriod(_selectedPeriod);

    return _transactions.where((t) {
      // Date filter
      final inRange = t.date.isAfter(range.start.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(range.end.add(const Duration(seconds: 1)));
      if (!inRange) return false;

      // Type filter
      if (_selectedTypeFilter != null && t.type != _selectedTypeFilter) {
        return false;
      }

      // Category filter
      if (_selectedCategoryId != null && t.categoryId != _selectedCategoryId) {
        return false;
      }

      // Search filter
      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        final matchTitle = t.title.toLowerCase().contains(query);
        final matchNotes = (t.notes ?? '').toLowerCase().contains(query);
        final matchMethod = (t.paymentMethod ?? '').toLowerCase().contains(query);
        if (!matchTitle && !matchNotes && !matchMethod) return false;
      }

      return true;
    }).toList();
  }

  // Grouped transactions by day for clean list view
  Map<DateTime, List<TransactionModel>> get groupedFilteredTransactions {
    final list = filteredTransactions;
    final Map<DateTime, List<TransactionModel>> groups = {};

    for (final item in list) {
      final dateKey = DateTime(item.date.year, item.date.month, item.date.day);
      if (!groups.containsKey(dateKey)) {
        groups[dateKey] = [];
      }
      groups[dateKey]!.add(item);
    }

    return groups;
  }

  // Recent transactions for Dashboard (limit 5)
  List<TransactionModel> get recentTransactions {
    final sorted = List<TransactionModel>.from(_transactions)
      ..sort((a, b) => b.date.compareTo(a.date));
    return sorted.take(5).toList();
  }

  // Financial Computations for filtered period
  double get totalIncome {
    return filteredTransactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return filteredTransactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get netBalance => totalIncome - totalExpense;

  // Total All-Time Balance
  double get overallBalance {
    final inc = _transactions.where((t) => t.isIncome).fold(0.0, (sum, t) => sum + t.amount);
    final exp = _transactions.where((t) => t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
    return inc - exp;
  }

  double get overallTotalIncome {
    return _transactions.where((t) => t.isIncome).fold(0.0, (sum, t) => sum + t.amount);
  }

  double get overallTotalExpense {
    return _transactions.where((t) => t.isExpense).fold(0.0, (sum, t) => sum + t.amount);
  }

  // Current Month Specific Expense (for Budget tracker)
  double get currentMonthExpense {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.isExpense &&
            t.date.year == now.year &&
            t.date.month == now.month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get currentMonthIncome {
    final now = DateTime.now();
    return _transactions
        .where((t) =>
            t.isIncome &&
            t.date.year == now.year &&
            t.date.month == now.month)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get savingsRate {
    if (totalIncome <= 0) return 0.0;
    final rate = (netBalance / totalIncome) * 100;
    return rate.clamp(-100.0, 100.0);
  }

  // Category Breakdown for Statistics Screen
  Map<String, double> getCategoryBreakdown(TransactionType type) {
    final range = getDateRangeForPeriod(_selectedPeriod);
    final Map<String, double> map = {};

    final items = _transactions.where((t) {
      final inRange = t.date.isAfter(range.start.subtract(const Duration(seconds: 1))) &&
          t.date.isBefore(range.end.add(const Duration(seconds: 1)));
      return inRange && t.type == type;
    });

    for (final item in items) {
      map[item.categoryId] = (map[item.categoryId] ?? 0.0) + item.amount;
    }

    return map;
  }

  // Monthly / Weekly Bar Chart data: get last 6 months or 7 days
  List<Map<String, dynamic>> getLast6MonthsComparison() {
    final now = DateTime.now();
    final List<Map<String, dynamic>> result = [];

    for (int i = 5; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      final year = monthDate.year;
      final month = monthDate.month;

      final monthTransactions = _transactions.where(
        (t) => t.date.year == year && t.date.month == month,
      );

      final income = monthTransactions
          .where((t) => t.isIncome)
          .fold(0.0, (sum, t) => sum + t.amount);

      final expense = monthTransactions
          .where((t) => t.isExpense)
          .fold(0.0, (sum, t) => sum + t.amount);

      result.add({
        'month': month,
        'year': year,
        'date': monthDate,
        'income': income,
        'expense': expense,
      });
    }

    return result;
  }

  // CRUD Operations
  Future<void> addTransaction(TransactionModel transaction) async {
    if (_userId == null) return;
    final toInsert = transaction.userId.isNotEmpty
        ? transaction
        : transaction.copyWith(userId: _userId);
    await _dbHelper.insertTransaction(toInsert);
    await fetchTransactions();
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    if (_userId == null) return;
    final toUpdate = transaction.userId.isNotEmpty
        ? transaction
        : transaction.copyWith(userId: _userId);
    await _dbHelper.updateTransaction(toUpdate);
    await fetchTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    if (_userId == null) return;
    await _dbHelper.deleteTransaction(id, _userId!);
    await fetchTransactions();
  }

  Future<void> clearAllData() async {
    if (_userId == null) return;
    await _dbHelper.clearUserData(_userId!);
    await fetchTransactions();
  }
}
