import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/date_formatter.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import '../../widgets/empty_state_view.dart';
import 'add_edit_transaction_screen.dart';
import 'transaction_detail_modal.dart';
import 'widgets/transaction_filter_sheet.dart';
import 'widgets/transaction_item_card.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Transaksi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list_rounded),
            onPressed: () => TransactionFilterSheet.show(context),
          ),
        ],
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, txProvider, child) {
          final grouped = txProvider.groupedFilteredTransactions;
          final totalCount = txProvider.filteredTransactions.length;
          final hasActiveFilters = txProvider.selectedPeriod != PeriodFilter.thisMonth ||
              txProvider.selectedTypeFilter != null ||
              txProvider.selectedCategoryId != null ||
              txProvider.searchQuery.isNotEmpty;

          return Column(
            children: [
              // Search and Filter Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.surfaceDark : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark ? AppColors.borderDark : AppColors.borderLight,
                          ),
                        ),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (val) => txProvider.setSearchQuery(val),
                          decoration: InputDecoration(
                            hintText: 'Cari transaksi...',
                            prefixIcon: const Icon(Icons.search_rounded, size: 20),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(Icons.clear, size: 18),
                                    onPressed: () {
                                      _searchController.clear();
                                      txProvider.setSearchQuery('');
                                    },
                                  )
                                : null,
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: () => TransactionFilterSheet.show(context),
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: hasActiveFilters
                              ? AppColors.primary
                              : (isDark ? AppColors.surfaceDark : Colors.white),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: hasActiveFilters
                                ? AppColors.primary
                                : (isDark ? AppColors.borderDark : AppColors.borderLight),
                          ),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          size: 22,
                          color: hasActiveFilters
                              ? Colors.white
                              : (isDark ? Colors.white70 : Colors.black87),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Filter summary bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '$totalCount Transaksi ditemukan',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    if (hasActiveFilters)
                      InkWell(
                        onTap: () {
                          _searchController.clear();
                          txProvider.resetFilters();
                        },
                        child: const Text(
                          'Hapus Filter',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // Transaction List
              Expanded(
                child: grouped.isEmpty
                    ? EmptyStateView(
                        icon: Icons.receipt_long_outlined,
                        title: 'Tidak ada transaksi',
                        message: hasActiveFilters
                            ? 'Tidak ada transaksi yang cocok dengan filter Anda'
                            : 'Belum ada catatan transaksi. Mulai tambahkan sekarang!',
                        actionLabel: 'Tambah Transaksi',
                        onAction: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AddEditTransactionScreen(),
                            ),
                          );
                        },
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8)
                            .copyWith(bottom: 80),
                        itemCount: grouped.keys.length,
                        itemBuilder: (context, dateIndex) {
                          final dateKey = grouped.keys.elementAt(dateIndex);
                          final dayTransactions = grouped[dateKey]!;

                          // Calculate daily total
                          final dayIncome = dayTransactions
                              .where((t) => t.isIncome)
                              .fold(0.0, (sum, t) => sum + t.amount);
                          final dayExpense = dayTransactions
                              .where((t) => t.isExpense)
                              .fold(0.0, (sum, t) => sum + t.amount);
                          final dayNet = dayIncome - dayExpense;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Date Header Section
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 8),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      DateFormatter.formatGroupingHeader(dateKey),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? AppColors.textSecondaryDark
                                            : AppColors.textSecondaryLight,
                                      ),
                                    ),
                                    Text(
                                      CurrencyFormatter.format(dayNet),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: dayNet >= 0
                                            ? AppColors.income
                                            : AppColors.expense,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Items in this day
                              ...dayTransactions.map((tx) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 8),
                                  child: TransactionItemCard(
                                    transaction: tx,
                                    showDate: false,
                                    onTap: () {
                                      TransactionDetailModal.show(
                                        context,
                                        transaction: tx,
                                        onEdit: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => AddEditTransactionScreen(
                                                transactionToEdit: tx,
                                              ),
                                            ),
                                          );
                                        },
                                        onDelete: () => _deleteWithUndo(context, txProvider, tx),
                                      );
                                    },
                                    onDelete: () => _deleteWithUndo(context, txProvider, tx),
                                  ),
                                );
                              }),
                              const SizedBox(height: 8),
                            ],
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddEditTransactionScreen(),
            ),
          );
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  void _deleteWithUndo(
    BuildContext context,
    TransactionProvider txProvider,
    TransactionModel item,
  ) {
    txProvider.deleteTransaction(item.id);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Transaksi "${item.title}" dihapus'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Urungkan',
          textColor: Colors.amberAccent,
          onPressed: () {
            txProvider.addTransaction(item);
          },
        ),
      ),
    );
  }
}
