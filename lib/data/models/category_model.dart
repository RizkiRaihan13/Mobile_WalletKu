import 'package:flutter/material.dart';

enum CategoryType {
  expense,
  income,
}

class CategoryModel {
  final String id;
  final String? userId;
  final String name;
  final String iconName;
  final int colorValue;
  final CategoryType type;
  final bool isDefault;

  CategoryModel({
    required this.id,
    this.userId,
    required this.name,
    required this.iconName,
    required this.colorValue,
    required this.type,
    this.isDefault = false,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'icon_name': iconName,
      'color_value': colorValue,
      'type': type.name,
      'is_default': isDefault ? 1 : 0,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      id: map['id'] as String,
      userId: map['user_id'] as String?,
      name: map['name'] as String,
      iconName: map['icon_name'] as String,
      colorValue: map['color_value'] as int,
      type: map['type'] == 'income' ? CategoryType.income : CategoryType.expense,
      isDefault: (map['is_default'] as int? ?? 0) == 1,
    );
  }

  CategoryModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? iconName,
    int? colorValue,
    CategoryType? type,
    bool? isDefault,
  }) {
    return CategoryModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      iconName: iconName ?? this.iconName,
      colorValue: colorValue ?? this.colorValue,
      type: type ?? this.type,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  static List<CategoryModel> get defaultCategories => [
    // Expense Categories
    CategoryModel(
      id: 'cat_exp_food',
      name: 'Makanan & Minuman',
      iconName: 'fastfood',
      colorValue: 0xFFF97316, // Orange
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_exp_transport',
      name: 'Transportasi',
      iconName: 'directions_car',
      colorValue: 0xFF3B82F6, // Blue
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_exp_shopping',
      name: 'Belanja & Belanjaan',
      iconName: 'shopping_bag',
      colorValue: 0xFF8B5CF6, // Violet
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_exp_bills',
      name: 'Tagihan & Listrik',
      iconName: 'receipt_long',
      colorValue: 0xFFEF4444, // Red
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_exp_housing',
      name: 'Tempat Tinggal',
      iconName: 'home',
      colorValue: 0xFF6366F1, // Indigo
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_exp_entertainment',
      name: 'Hiburan & Hobi',
      iconName: 'sports_esports',
      colorValue: 0xFFEC4899, // Pink
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_exp_health',
      name: 'Kesehatan & Medis',
      iconName: 'medical_services',
      colorValue: 0xFF14B8A6, // Teal
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_exp_education',
      name: 'Pendidikan & Kursus',
      iconName: 'school',
      colorValue: 0xFF06B6D4, // Cyan
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_exp_gift',
      name: 'Hadiah & Donasi',
      iconName: 'card_giftcard',
      colorValue: 0xFFF59E0B, // Amber
      type: CategoryType.expense,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_exp_other',
      name: 'Pengeluaran Lain',
      iconName: 'more_horiz',
      colorValue: 0xFF64748B, // Slate
      type: CategoryType.expense,
      isDefault: true,
    ),

    // Income Categories
    CategoryModel(
      id: 'cat_inc_salary',
      name: 'Gaji Utama',
      iconName: 'account_balance_wallet',
      colorValue: 0xFF10B981, // Emerald
      type: CategoryType.income,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_inc_freelance',
      name: 'Freelance & Side Job',
      iconName: 'work',
      colorValue: 0xFF06B6D4, // Cyan
      type: CategoryType.income,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_inc_investment',
      name: 'Investasi & Deviden',
      iconName: 'trending_up',
      colorValue: 0xFF3B82F6, // Blue
      type: CategoryType.income,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_inc_bonus',
      name: 'Bonus & THR',
      iconName: 'redeem',
      colorValue: 0xFFF59E0B, // Amber
      type: CategoryType.income,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_inc_business',
      name: 'Hasil Usaha & Toko',
      iconName: 'store',
      colorValue: 0xFF84CC16, // Lime
      type: CategoryType.income,
      isDefault: true,
    ),
    CategoryModel(
      id: 'cat_inc_other',
      name: 'Pemasukan Lain',
      iconName: 'payments',
      colorValue: 0xFF64748B, // Slate
      type: CategoryType.income,
      isDefault: true,
    ),
  ];
}
