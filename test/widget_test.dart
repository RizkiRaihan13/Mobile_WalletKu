import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_expense_tracker/data/models/category_model.dart';
import 'package:mobile_expense_tracker/data/models/transaction_model.dart';
import 'package:mobile_expense_tracker/data/models/user_model.dart';
import 'package:mobile_expense_tracker/core/utils/currency_formatter.dart';

void main() {
  group('Expense Tracker Model & Formatter Tests', () {
    test('CurrencyFormatter formats IDR correctly', () {
      final formatted = CurrencyFormatter.format(150000);
      expect(formatted, contains('150.000'));
    });

    test('CurrencyFormatter parses string correctly', () {
      final parsed = CurrencyFormatter.parse('Rp 250.000');
      expect(parsed, 250000.0);
    });

    test('CategoryModel maps correctly', () {
      final cat = CategoryModel(
        id: 'cat_test_1',
        name: 'Test Category',
        iconName: 'fastfood',
        colorValue: 0xFFEF4444,
        type: CategoryType.expense,
        isDefault: true,
      );

      final map = cat.toMap();
      expect(map['id'], 'cat_test_1');
      expect(map['name'], 'Test Category');

      final fromMap = CategoryModel.fromMap(map);
      expect(fromMap.id, cat.id);
      expect(fromMap.type, CategoryType.expense);
      expect(fromMap.isDefault, true);
    });

    test('TransactionModel maps correctly', () {
      final now = DateTime.now();
      final tx = TransactionModel(
        id: 'tx_1',
        title: 'Makan Siang',
        amount: 25000,
        type: TransactionType.expense,
        categoryId: 'cat_exp_food',
        date: now,
        notes: 'Nasi padang',
        paymentMethod: 'Tunai',
      );

      final map = tx.toMap();
      expect(map['id'], 'tx_1');
      expect(map['amount'], 25000.0);

      final fromMap = TransactionModel.fromMap(map);
      expect(fromMap.id, tx.id);
      expect(fromMap.isExpense, true);
      expect(fromMap.isIncome, false);
      expect(fromMap.notes, 'Nasi padang');
    });

    test('UserModel maps and hashes correctly', () {
      final now = DateTime.now();
      final hash = UserModel.hashPassword('secret123');
      final user = UserModel(
        id: 'user_1',
        name: 'Raihan Pratama',
        email: 'raihan@example.com',
        passwordHash: hash,
        avatarColor: 0xFF0D9488,
        createdAt: now,
      );

      final map = user.toMap();
      expect(map['id'], 'user_1');
      expect(map['email'], 'raihan@example.com');
      expect(map['password_hash'], hash);

      final fromMap = UserModel.fromMap(map);
      expect(fromMap.name, 'Raihan Pratama');
      expect(fromMap.initials, 'RP');
      expect(UserModel.hashPassword('secret123'), hash);
      expect(UserModel.hashPassword('different'), isNot(equals(hash)));
    });

    test('ThousandsSeparatorInputFormatter formats and caps at 1 Billion', () {
      expect(CurrencyFormatter.formatPlainDigits(1000000), '1.000.000');
      expect(CurrencyFormatter.formatPlainDigits(1500), '1.500');
      expect(CurrencyFormatter.formatPlainDigits(1000000000), '1.000.000.000');

      final formatter = ThousandsSeparatorInputFormatter(maxLimit: 1000000000);
      final update = formatter.formatEditUpdate(
        const TextEditingValue(text: ''),
        const TextEditingValue(text: '1000000'),
      );
      expect(update.text, '1.000.000');

      final overflowUpdate = formatter.formatEditUpdate(
        const TextEditingValue(text: '1.000.000'),
        const TextEditingValue(text: '999999999999'),
      );
      expect(overflowUpdate.text, '1.000.000.000');
    });
  });
}
