import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../data/models/transaction_model.dart';

class QuickActions extends StatelessWidget {
  final Function(TransactionType) onAddTransaction;
  final VoidCallback onStatsTap;
  final VoidCallback onCategoriesTap;

  const QuickActions({
    super.key,
    required this.onAddTransaction,
    required this.onStatsTap,
    required this.onCategoriesTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: [
        Expanded(
          child: _ActionCard(
            title: 'Pemasukan',
            icon: Icons.add_circle_rounded,
            color: AppColors.income,
            backgroundColor: isDark
                ? AppColors.income.withOpacity(0.15)
                : AppColors.incomeLight,
            onTap: () => onAddTransaction(TransactionType.income),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            title: 'Pengeluaran',
            icon: Icons.remove_circle_rounded,
            color: AppColors.expense,
            backgroundColor: isDark
                ? AppColors.expense.withOpacity(0.15)
                : AppColors.expenseLight,
            onTap: () => onAddTransaction(TransactionType.expense),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            title: 'Statistik',
            icon: Icons.analytics_rounded,
            color: AppColors.primary,
            backgroundColor: isDark
                ? AppColors.primary.withOpacity(0.15)
                : AppColors.primaryLight,
            onTap: onStatsTap,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionCard(
            title: 'Kategori',
            icon: Icons.category_rounded,
            color: Colors.amber.shade700,
            backgroundColor: isDark
                ? Colors.amber.shade700.withOpacity(0.15)
                : const Color(0xFFFFFBEB),
            onTap: onCategoriesTap,
          ),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 26),
            const SizedBox(height: 6),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 11,
                color: theme.textTheme.bodyMedium?.color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
