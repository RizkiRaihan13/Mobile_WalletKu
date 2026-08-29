import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/models/transaction_model.dart';
import '../../../../providers/category_provider.dart';
import '../../../../providers/transaction_provider.dart';

class TransactionFilterSheet extends StatefulWidget {
  const TransactionFilterSheet({super.key});

  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const TransactionFilterSheet(),
    );
  }

  @override
  State<TransactionFilterSheet> createState() => _TransactionFilterSheetState();
}

class _TransactionFilterSheetState extends State<TransactionFilterSheet> {
  late PeriodFilter _tempPeriod;
  TransactionType? _tempType;
  String? _tempCategoryId;
  DateTimeRange? _tempCustomRange;

  @override
  void initState() {
    super.initState();
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    _tempPeriod = txProvider.selectedPeriod;
    _tempType = txProvider.selectedTypeFilter;
    _tempCategoryId = txProvider.selectedCategoryId;
    _tempCustomRange = txProvider.customDateRange;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Consumer<CategoryProvider>(
        builder: (context, catProvider, child) {
          final availableCategories = _tempType == null
              ? catProvider.categories
              : (_tempType == TransactionType.expense
                  ? catProvider.expenseCategories
                  : catProvider.incomeCategories);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.borderDark : AppColors.borderLight,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filter Transaksi',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _tempPeriod = PeriodFilter.thisMonth;
                        _tempType = null;
                        _tempCategoryId = null;
                        _tempCustomRange = null;
                      });
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Filter by Type
              const Text(
                'Jenis Transaksi',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildTypeChip('Semua', null),
                  const SizedBox(width: 8),
                  _buildTypeChip('Pengeluaran', TransactionType.expense),
                  const SizedBox(width: 8),
                  _buildTypeChip('Pemasukan', TransactionType.income),
                ],
              ),

              const SizedBox(height: 18),

              // Filter by Period
              const Text(
                'Periode Waktu',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _buildPeriodChip('Hari Ini', PeriodFilter.today),
                  _buildPeriodChip('Minggu Ini', PeriodFilter.thisWeek),
                  _buildPeriodChip('Bulan Ini', PeriodFilter.thisMonth),
                  _buildPeriodChip('Tahun Ini', PeriodFilter.thisYear),
                  _buildPeriodChip('Semua Waktu', PeriodFilter.allTime),
                  _buildPeriodChip('Pilih Rentang', PeriodFilter.custom),
                ],
              ),

              if (_tempPeriod == PeriodFilter.custom) ...[
                const SizedBox(height: 12),
                InkWell(
                  onTap: () async {
                    final picked = await showDateRangePicker(
                      context: context,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                      initialDateRange: _tempCustomRange ??
                          DateTimeRange(
                            start: DateTime.now().subtract(const Duration(days: 30)),
                            end: DateTime.now(),
                          ),
                    );
                    if (picked != null) {
                      setState(() {
                        _tempCustomRange = picked;
                      });
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.cardDark : Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _tempCustomRange != null
                              ? '${DateFormatter.formatShort(_tempCustomRange!.start)} - ${DateFormatter.formatShort(_tempCustomRange!.end)}'
                              : 'Klik untuk memilih rentang tanggal',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        const Icon(Icons.date_range_rounded, color: AppColors.primary, size: 18),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 18),

              // Filter by Category
              const Text(
                'Kategori',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String?>(
                value: _tempCategoryId,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: isDark ? AppColors.cardDark : Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Semua Kategori', style: TextStyle(fontSize: 13)),
                  ),
                  ...availableCategories.map(
                    (cat) => DropdownMenuItem<String?>(
                      value: cat.id,
                      child: Text(cat.name, style: const TextStyle(fontSize: 13)),
                    ),
                  ),
                ],
                onChanged: (val) {
                  setState(() {
                    _tempCategoryId = val;
                  });
                },
              ),

              const SizedBox(height: 28),

              // Apply button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
                    txProvider.setPeriodFilter(_tempPeriod, customRange: _tempCustomRange);
                    txProvider.setTypeFilter(_tempType);
                    txProvider.setCategoryFilter(_tempCategoryId);
                    Navigator.pop(context);
                  },
                  child: const Text('Terapkan Filter'),
                ),
              ),
              const SizedBox(height: 12),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTypeChip(String label, TransactionType? type) {
    final isSelected = _tempType == type;
    return Expanded(
      child: FilterChip(
        label: Center(child: Text(label, style: const TextStyle(fontSize: 12))),
        selected: isSelected,
        selectedColor: AppColors.primary.withOpacity(0.2),
        checkmarkColor: AppColors.primary,
        onSelected: (selected) {
          setState(() {
            _tempType = selected ? type : null;
            _tempCategoryId = null; // reset category on type change
          });
        },
      ),
    );
  }

  Widget _buildPeriodChip(String label, PeriodFilter period) {
    final isSelected = _tempPeriod == period;
    return FilterChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: isSelected,
      selectedColor: AppColors.primary.withOpacity(0.2),
      checkmarkColor: AppColors.primary,
      onSelected: (selected) {
        if (selected) {
          setState(() {
            _tempPeriod = period;
          });
        }
      },
    );
  }
}
