class BudgetModel {
  final String id;
  final String userId;
  final int month; // 1 - 12
  final int year;
  final double monthlyLimit;

  BudgetModel({
    required this.id,
    this.userId = '',
    required this.month,
    required this.year,
    required this.monthlyLimit,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'month': month,
      'year': year,
      'monthly_limit': monthlyLimit,
    };
  }

  factory BudgetModel.fromMap(Map<String, dynamic> map) {
    return BudgetModel(
      id: map['id'] as String,
      userId: map['user_id'] as String? ?? '',
      month: map['month'] as int,
      year: map['year'] as int,
      monthlyLimit: (map['monthly_limit'] as num).toDouble(),
    );
  }

  BudgetModel copyWith({
    String? id,
    String? userId,
    int? month,
    int? year,
    double? monthlyLimit,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      month: month ?? this.month,
      year: year ?? this.year,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
    );
  }
}
