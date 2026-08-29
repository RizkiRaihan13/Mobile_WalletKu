import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/icon_helper.dart';
import '../../../../data/models/transaction_model.dart';
import '../../../../providers/category_provider.dart';

import '../../../../widgets/confirmation_dialog.dart';

class TransactionItemCard extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;
  final bool showDate;

  const TransactionItemCard({
    super.key,
    required this.transaction,
    this.onTap,
    this.onDelete,
    this.showDate = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Consumer<CategoryProvider>(
      builder: (context, catProvider, child) {
        final category = catProvider.getCategoryById(transaction.categoryId);
        final iconData = IconHelper.getIcon(category?.iconName);
        final categoryColor = category?.color ?? AppColors.primary;
        final isIncome = transaction.isIncome;

        final cardWidget = Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
              width: 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    // Category Icon Bubble
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: categoryColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        iconData,
                        color: categoryColor,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Title and Category / Time
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transaction.title,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              Text(
                                category?.name ?? 'Kategori',
                                style: TextStyle(
                                  color: isDark
                                      ? AppColors.textSecondaryDark
                                      : AppColors.textSecondaryLight,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (transaction.paymentMethod != null &&
                                  transaction.paymentMethod!.isNotEmpty) ...[
                                Text(
                                  ' • ${transaction.paymentMethod}',
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.textSecondaryDark.withOpacity(0.7)
                                        : AppColors.textSecondaryLight.withOpacity(0.8),
                                    fontSize: 11,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Amount and Date/Time
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          CurrencyFormatter.formatWithSign(transaction.amount, isIncome),
                          style: TextStyle(
                            color: isIncome ? AppColors.income : AppColors.expense,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          showDate
                              ? DateFormatter.formatRelative(transaction.date)
                              : DateFormatter.formatTime(transaction.date),
                          style: TextStyle(
                            color: isDark
                                ? AppColors.textSecondaryDark
                                : AppColors.textSecondaryLight,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        if (onDelete != null) {
          return Dismissible(
            key: Key(transaction.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: AppColors.expense,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              return await ConfirmationDialog.show(
                context,
                title: 'Hapus Transaksi',
                content: 'Apakah Anda yakin ingin menghapus transaksi "${transaction.title}" sebesar ${CurrencyFormatter.format(transaction.amount)}?',
                confirmText: 'Ya, Hapus',
                cancelText: 'Batal',
                confirmColor: AppColors.expense,
                icon: Icons.delete_outline_rounded,
              );
            },
            onDismissed: (direction) => onDelete?.call(),
            child: cardWidget,
          );
        }

        return cardWidget;
      },
    );
  }
}
