import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/icon_helper.dart';
import '../../data/models/category_model.dart';
import '../../providers/category_provider.dart';

class AddEditCategoryDialog extends StatefulWidget {
  final CategoryModel? categoryToEdit;
  final CategoryType initialType;

  const AddEditCategoryDialog({
    super.key,
    this.categoryToEdit,
    this.initialType = CategoryType.expense,
  });

  static Future<void> show(
    BuildContext context, {
    CategoryModel? categoryToEdit,
    CategoryType initialType = CategoryType.expense,
  }) {
    return showDialog(
      context: context,
      builder: (context) => AddEditCategoryDialog(
        categoryToEdit: categoryToEdit,
        initialType: initialType,
      ),
    );
  }

  @override
  State<AddEditCategoryDialog> createState() => _AddEditCategoryDialogState();
}

class _AddEditCategoryDialogState extends State<AddEditCategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late CategoryType _selectedType;
  late String _selectedIconName;
  late Color _selectedColor;

  @override
  void initState() {
    super.initState();
    final edit = widget.categoryToEdit;
    if (edit != null) {
      _nameController = TextEditingController(text: edit.name);
      _selectedType = edit.type;
      _selectedIconName = edit.iconName;
      _selectedColor = edit.color;
    } else {
      _nameController = TextEditingController();
      _selectedType = widget.initialType;
      _selectedIconName = 'fastfood';
      _selectedColor = AppColors.categoryPalette.first;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isEditing = widget.categoryToEdit != null;
    final allIcons = IconHelper.getAllIconNames();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Container(
        padding: const EdgeInsets.all(20),
        constraints: const BoxConstraints(maxWidth: 420, maxHeight: 600),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit Kategori' : 'Tambah Kategori',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Preview Icon Badge
                      Center(
                        child: Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: _selectedColor.withOpacity(0.18),
                            shape: BoxShape.circle,
                            border: Border.all(color: _selectedColor, width: 2),
                          ),
                          child: Icon(
                            IconHelper.getIcon(_selectedIconName),
                            color: _selectedColor,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Name textfield
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Nama Kategori',
                          hintText: 'cth: Kopi & Nongkrong',
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama kategori wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Type Selector
                      const Text(
                        'Jenis Kategori',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Pengeluaran'),
                              selected: _selectedType == CategoryType.expense,
                              selectedColor: AppColors.expense.withOpacity(0.2),
                              onSelected: isEditing ? null : (selected) {
                                if (selected) {
                                  setState(() => _selectedType = CategoryType.expense);
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Pemasukan'),
                              selected: _selectedType == CategoryType.income,
                              selectedColor: AppColors.income.withOpacity(0.2),
                              onSelected: isEditing ? null : (selected) {
                                if (selected) {
                                  setState(() => _selectedType = CategoryType.income);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Color Palette
                      const Text(
                        'Pilih Warna',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: AppColors.categoryPalette.map((color) {
                          final isSelected = _selectedColor.value == color.value;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedColor = color),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: isSelected
                                    ? Border.all(
                                        color: isDark ? Colors.white : Colors.black,
                                        width: 2.5,
                                      )
                                    : null,
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Icon Grid
                      const Text(
                        'Pilih Ikon',
                        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        height: 140,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.surfaceDark : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? AppColors.borderDark : AppColors.borderLight,
                          ),
                        ),
                        child: GridView.builder(
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 6,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: allIcons.length,
                          itemBuilder: (context, index) {
                            final iconName = allIcons[index];
                            final iconData = IconHelper.getIcon(iconName);
                            final isSelected = iconName == _selectedIconName;

                            return InkWell(
                              onTap: () => setState(() => _selectedIconName = iconName),
                              borderRadius: BorderRadius.circular(8),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? _selectedColor.withOpacity(0.25)
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(8),
                                  border: isSelected
                                      ? Border.all(color: _selectedColor, width: 1.5)
                                      : null,
                                ),
                                child: Icon(
                                  iconData,
                                  size: 20,
                                  color: isSelected
                                      ? _selectedColor
                                      : (isDark ? Colors.white70 : Colors.black87),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _saveCategory(context),
                  child: Text(
                    isEditing ? 'Simpan Perubahan' : 'Tambah Kategori',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _saveCategory(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final catProvider = Provider.of<CategoryProvider>(context, listen: false);

    if (widget.categoryToEdit != null) {
      final updated = widget.categoryToEdit!.copyWith(
        name: _nameController.text.trim(),
        iconName: _selectedIconName,
        colorValue: _selectedColor.value,
        type: _selectedType,
      );
      catProvider.updateCategory(updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori berhasil diperbarui!')),
      );
    } else {
      final newCategory = CategoryModel(
        id: 'cat_${_selectedType.name}_${const Uuid().v4().substring(0, 8)}',
        name: _nameController.text.trim(),
        iconName: _selectedIconName,
        colorValue: _selectedColor.value,
        type: _selectedType,
        isDefault: false,
      );
      catProvider.addCategory(newCategory);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori baru ditambahkan!')),
      );
    }

    Navigator.pop(context);
  }
}
