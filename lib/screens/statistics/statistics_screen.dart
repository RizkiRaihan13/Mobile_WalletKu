import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/transaction_model.dart';
import '../../providers/transaction_provider.dart';
import 'widgets/category_breakdown_list.dart';
import 'widgets/category_pie_chart.dart';
import 'widgets/income_expense_bar_chart.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  TransactionType _chartType = TransactionType.expense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik & Laporan'),
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, txProvider, child) {
          final totalIncome = txProvider.totalIncome;
          final totalExpense = txProvider.totalExpense;
          final netBalance = txProvider.netBalance;
          final savingsRate = txProvider.savingsRate;

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Period Filter Selector
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildPeriodChip(context, txProvider, 'Hari Ini', PeriodFilter.today),
                      const SizedBox(width: 8),
                      _buildPeriodChip(context, txProvider, 'Minggu Ini', PeriodFilter.thisWeek),
                      const SizedBox(width: 8),
                      _buildPeriodChip(context, txProvider, 'Bulan Ini', PeriodFilter.thisMonth),
                      const SizedBox(width: 8),
                      _buildPeriodChip(context, txProvider, 'Tahun Ini', PeriodFilter.thisYear),
                      const SizedBox(width: 8),
                      _buildPeriodChip(context, txProvider, 'Semua Waktu', PeriodFilter.allTime),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                // KPI Metric Cards (2x2 Grid)
                Row(
                  children: [
                    Expanded(
                      child: _KPICard(
                        title: 'Total Pemasukan',
                        amount: CurrencyFormatter.format(totalIncome),
                        color: AppColors.income,
                        icon: Icons.arrow_downward_rounded,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _KPICard(
                        title: 'Total Pengeluaran',
                        amount: CurrencyFormatter.format(totalExpense),
                        color: AppColors.expense,
                        icon: Icons.arrow_upward_rounded,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _KPICard(
                        title: 'Saldo Bersih',
                        amount: CurrencyFormatter.format(netBalance),
                        color: netBalance >= 0 ? AppColors.primary : AppColors.expense,
                        icon: Icons.account_balance_wallet_rounded,
                        isDark: isDark,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _KPICard(
                        title: 'Tingkat Tabungan',
                        amount: '${savingsRate.toStringAsFixed(1)}%',
                        color: savingsRate >= 20 ? AppColors.income : Colors.amber.shade700,
                        icon: Icons.savings_rounded,
                        isDark: isDark,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Bar Chart (Tren 6 Bulan)
                const IncomeExpenseBarChart(),

                const SizedBox(height: 24),

                // Category Breakdown Header & Toggle (Pengeluaran / Pemasukan)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Distribusi Kategori',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.surfaceDark : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.all(3),
                      child: Row(
                        children: [
                          _buildTypeToggleButton('Pengeluaran', TransactionType.expense),
                          _buildTypeToggleButton('Pemasukan', TransactionType.income),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Pie Chart
                CategoryPieChart(type: _chartType),

                const SizedBox(height: 20),

                // Ranked Category Breakdown List
                CategoryBreakdownList(type: _chartType),

                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPeriodChip(
    BuildContext context,
    TransactionProvider txProvider,
    String label,
    PeriodFilter period,
  ) {
    final isSelected = txProvider.selectedPeriod == period;

    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: isSelected,
      selectedColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : null,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
      ),
      onSelected: (selected) {
        if (selected) {
          txProvider.setPeriodFilter(period);
        }
      },
    );
  }

  Widget _buildTypeToggleButton(String title, TransactionType type) {
    final isSelected = _chartType == type;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: () {
        setState(() {
          _chartType = type;
        });
      },
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? (type == TransactionType.expense ? AppColors.expense : AppColors.income)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected
                ? Colors.white
                : (isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight),
          ),
        ),
      ),
    );
  }
}

class _KPICard extends StatelessWidget {
  final String title;
  final String amount;
  final Color color;
  final IconData icon;
  final bool isDark;

  const _KPICard({
    required this.title,
    required this.amount,
    required this.color,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : AppColors.cardLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            amount,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: color,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
