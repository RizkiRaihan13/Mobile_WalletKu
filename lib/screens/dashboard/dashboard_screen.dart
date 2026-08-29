import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../providers/auth_provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/category_provider.dart';
import '../../providers/transaction_provider.dart';
import '../categories/category_management_screen.dart';
import '../transactions/add_edit_transaction_screen.dart';
import 'widgets/balance_card.dart';
import 'widgets/budget_progress_card.dart';
import 'widgets/quick_actions.dart';
import 'widgets/recent_transactions.dart';

class DashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToTransactions;
  final VoidCallback onNavigateToStatistics;

  const DashboardScreen({
    super.key,
    required this.onNavigateToTransactions,
    required this.onNavigateToStatistics,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await Future.wait([
              context.read<TransactionProvider>().fetchTransactions(),
              context.read<CategoryProvider>().fetchCategories(),
              context.read<BudgetProvider>().loadBudget(DateTime.now().month, DateTime.now().year),
            ]);
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Greeting Header & Period Selector
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, child) {
                        final userName = authProvider.currentUser?.name.split(' ').first ?? 'Pengguna';
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Halo, $userName!',
                              style: TextStyle(
                                fontSize: 14,
                                color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'WalletKu',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    Consumer<TransactionProvider>(
                      builder: (context, txProvider, child) {
                        return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.surfaceDark : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark ? AppColors.borderDark : AppColors.borderLight,
                            ),
                          ),
                          child: DropdownButtonHideUnderline(
                            child: DropdownButton<PeriodFilter>(
                              value: txProvider.selectedPeriod,
                              icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                              isDense: true,
                              borderRadius: BorderRadius.circular(16),
                              items: const [
                                DropdownMenuItem(
                                  value: PeriodFilter.today,
                                  child: Text('Hari Ini', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ),
                                DropdownMenuItem(
                                  value: PeriodFilter.thisWeek,
                                  child: Text('Minggu Ini', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ),
                                DropdownMenuItem(
                                  value: PeriodFilter.thisMonth,
                                  child: Text('Bulan Ini', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ),
                                DropdownMenuItem(
                                  value: PeriodFilter.thisYear,
                                  child: Text('Tahun Ini', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ),
                                DropdownMenuItem(
                                  value: PeriodFilter.allTime,
                                  child: Text('Semua Waktu', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ),
                              ],
                              onChanged: (val) {
                                if (val != null) {
                                  txProvider.setPeriodFilter(val);
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Balance Card
                const BalanceCard(),

                const SizedBox(height: 16),

                // Budget Progress Card
                BudgetProgressCard(
                  onSetBudgetTap: () => _showSetBudgetDialog(context),
                ),

                const SizedBox(height: 20),

                // Quick Action Buttons
                QuickActions(
                  onAddTransaction: (type) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddEditTransactionScreen(
                          initialType: type,
                        ),
                      ),
                    );
                  },
                  onStatsTap: onNavigateToStatistics,
                  onCategoriesTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CategoryManagementScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Recent Transactions
                RecentTransactions(
                  onViewAll: onNavigateToTransactions,
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSetBudgetDialog(BuildContext context) {
    final budgetProvider = Provider.of<BudgetProvider>(context, listen: false);
    final controller = TextEditingController(
      text: budgetProvider.monthlyLimit > 0
          ? CurrencyFormatter.formatPlainDigits(budgetProvider.monthlyLimit.toInt())
          : '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.track_changes_rounded, color: AppColors.primary),
            SizedBox(width: 10),
            Text('Atur Anggaran Bulanan', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tentukan batas maksimal pengeluaran Anda untuk bulan ini.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [
                ThousandsSeparatorInputFormatter(maxLimit: 1000000000),
              ],
              decoration: const InputDecoration(
                prefixText: 'Rp ',
                hintText: 'cth: 3.000.000',
                labelText: 'Batas Nominal',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text.replaceAll('.', '').trim()) ?? 0;
              budgetProvider.setMonthlyLimit(val);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Anggaran bulanan berhasil disimpan!')),
              );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}
