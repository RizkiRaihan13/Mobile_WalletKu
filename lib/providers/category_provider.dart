import 'package:flutter/foundation.dart';
import '../data/database/database_helper.dart';
import '../data/models/category_model.dart';

class CategoryProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;
  String? _userId;
  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  String? get userId => _userId;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  List<CategoryModel> get expenseCategories =>
      _categories.where((c) => c.type == CategoryType.expense).toList();

  List<CategoryModel> get incomeCategories =>
      _categories.where((c) => c.type == CategoryType.income).toList();

  CategoryProvider({String? userId}) {
    if (userId != null) {
      setUserId(userId);
    }
  }

  void setUserId(String? userId) {
    if (_userId == userId && _categories.isNotEmpty) return;
    _userId = userId;
    if (_userId != null) {
      fetchCategories();
    } else {
      _categories = [];
      notifyListeners();
    }
  }

  Future<void> fetchCategories() async {
    if (_userId == null) {
      _categories = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      _categories = await _dbHelper.getAllCategories(_userId!);
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  CategoryModel? getCategoryById(String id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  Future<void> addCategory(CategoryModel category) async {
    if (_userId == null) return;
    final toInsert = category.copyWith(userId: _userId);
    await _dbHelper.insertCategory(toInsert);
    await fetchCategories();
  }

  Future<void> updateCategory(CategoryModel category) async {
    if (_userId == null) return;
    final toUpdate = category.copyWith(userId: _userId);
    await _dbHelper.updateCategory(toUpdate);
    await fetchCategories();
  }

  Future<bool> deleteCategory(String id) async {
    if (_userId == null) return false;
    final cat = getCategoryById(id);
    if (cat == null || cat.isDefault) {
      return false; // Cannot delete default categories
    }

    final usageCount = await _dbHelper.countTransactionsWithCategory(id, _userId!);
    if (usageCount > 0) {
      return false; // Has transactions
    }

    await _dbHelper.deleteCategory(id, _userId!);
    await fetchCategories();
    return true;
  }

  Future<int> countCategoryUsage(String id) async {
    if (_userId == null) return 0;
    return await _dbHelper.countTransactionsWithCategory(id, _userId!);
  }
}
