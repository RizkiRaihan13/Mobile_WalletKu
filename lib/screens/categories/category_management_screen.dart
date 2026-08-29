import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/icon_helper.dart';
import '../../data/models/category_model.dart';
import '../../providers/category_provider.dart';
import '../../widgets/confirmation_dialog.dart';
import 'add_edit_category_dialog.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Kategori'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          indicatorWeight: 3,
          labelColor: AppColors.primary,
          unselectedLabelColor: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'Pengeluaran'),
            Tab(text: 'Pemasukan'),
          ],
        ),
      ),
      body: Consumer<CategoryProvider>(
        builder: (context, catProvider, child) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildCategoryList(context, catProvider.expenseCategories, CategoryType.expense),
              _buildCategoryList(context, catProvider.incomeCategories, CategoryType.income),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          final activeType = _tabController.index == 0
              ? CategoryType.expense
              : CategoryType.income;
          AddEditCategoryDialog.show(context, initialType: activeType);
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah Kategori'),
      ),
    );
  }

  Widget _buildCategoryList(
    BuildContext context,
    List<CategoryModel> list,
    CategoryType type,
  ) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (list.isEmpty) {
      return Center(
        child: Text(
          'Tidak ada kategori',
          style: TextStyle(
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16).copyWith(bottom: 80),
      itemCount: list.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final cat = list[index];
        final iconData = IconHelper.getIcon(cat.iconName);
        final color = cat.color;

        return Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.cardDark : AppColors.cardLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              // Icon
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(iconData, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              // Title & Type Badge
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cat.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: cat.isDefault
                            ? (isDark ? Colors.white12 : Colors.grey.shade200)
                            : AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        cat.isDefault ? 'Bawaan Sistem' : 'Kustom',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: cat.isDefault
                              ? (isDark ? Colors.white70 : Colors.black54)
                              : AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Action Buttons
              if (!cat.isDefault) ...[
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: () {
                    AddEditCategoryDialog.show(
                      context,
                      categoryToEdit: cat,
                      initialType: cat.type,
                    );
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.expense, size: 20),
                  onPressed: () => _handleDeleteCategory(context, cat),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _handleDeleteCategory(BuildContext context, CategoryModel cat) async {
    final catProvider = Provider.of<CategoryProvider>(context, listen: false);
    final usageCount = await catProvider.countCategoryUsage(cat.id);

    if (!mounted) return;

    if (usageCount > 0) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Tidak Dapat Menghapus'),
          content: Text(
            'Kategori "${cat.name}" masih digunakan oleh $usageCount transaksi. Silakan hapus atau ubah kategori transaksi tersebut terlebih dahulu.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    final confirmed = await ConfirmationDialog.show(
      context,
      title: 'Hapus Kategori',
      content: 'Apakah Anda yakin ingin menghapus kategori "${cat.name}"?',
    );

    if (confirmed == true && mounted) {
      final success = await catProvider.deleteCategory(cat.id);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Kategori "${cat.name}" berhasil dihapus')),
        );
      }
    }
  }
}
