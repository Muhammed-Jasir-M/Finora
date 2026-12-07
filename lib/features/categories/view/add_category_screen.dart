import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:finora/core/constants/category_colors.dart';
import 'package:finora/core/constants/category_icons.dart';
import 'package:finora/core/constants/colors.dart';
import 'package:finora/core/constants/sizes.dart';
import 'package:finora/core/utils/helper_functions.dart';
import 'package:finora/data/models/category/category_model.dart';
import 'package:finora/data/models/enum/enum.dart';
import 'package:finora/features/categories/bloc/category_bloc.dart';
import 'package:finora/features/transactions/bloc/transaction_bloc.dart';
import 'package:finora/shared/widgets/appbar.dart';
import 'package:finora/shared/widgets/button.dart';
import 'package:finora/shared/widgets/text_form_field.dart';
import 'package:finora/shared/widgets/transaction_tile.dart';

class AddCategoryScreen extends StatefulWidget {
  const AddCategoryScreen({super.key, this.category, this.initialType});

  final CategoryModel? category;
  final TransactionType? initialType;

  bool get isEditing => category != null;

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  int iconSelected = 0;
  Color selectedColor = categoryColorSwatches.first;
  TransactionType selectedType = TransactionType.expense;

  bool isCategoryLoading = false;
  bool _hasLinkedTransactions = false;
  bool _linkedTransactionsChecked = false;

  final titleController = TextEditingController();
  final ScrollController _iconGridController = ScrollController();

  TextStyle? _sectionLabelStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          fontSize: MSizes.formLabelSize,
        );
  }

  @override
  void dispose() {
    titleController.dispose();
    _iconGridController.dispose();
    super.dispose();
  }

  void _onTitleChanged() => setState(() {});

  @override
  void initState() {
    super.initState();
    titleController.addListener(_onTitleChanged);

    if (widget.isEditing) {
      final category = widget.category!;
      titleController.text = category.title;
      iconSelected = category.iconIndex;
      selectedColor = Color(category.color);
      selectedType = category.type;
    } else if (widget.initialType != null) {
      selectedType = widget.initialType!;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.isEditing && !_linkedTransactionsChecked) {
      _linkedTransactionsChecked = true;
      _hasLinkedTransactions = context
          .read<TransactionBloc>()
          .repository
          .hasTransactionsForCategory(widget.category!.cId);
    }
  }

  Future<void> _openCustomColorPicker() async {
    final isDark = MHelperFunctions.isDarkMode(context);
    final sheetBg = isDark ? MColors.cardDark : MColors.cardLight;
    final handleColor = isDark ? MColors.darkBorder : MColors.lightBorder;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        Color tempColor = selectedColor;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            return Material(
              color: sheetBg,
              shape: RoundedRectangleBorder(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(16)),
                side: BorderSide(
                  color: isDark ? MColors.darkBorder : MColors.lightBorder,
                  width: 1.0,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  20,
                  12,
                  20,
                  MediaQuery.of(ctx).viewInsets.bottom + 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: handleColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Custom Color',
                      style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 16),
                    ColorPicker(
                      pickerColor: tempColor,
                      onColorChanged: (value) {
                        setSheetState(() => tempColor = value);
                        setState(() => selectedColor = value);
                      },
                      enableAlpha: false,
                      displayThumbColor: true,
                      paletteType: PaletteType.hsvWithHue,
                    ),
                    const SizedBox(height: 20),
                    MButton(
                      btnTitle: 'Select Color',
                      width: double.infinity,
                      onTap: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isCategoryLoading = true);

    if (widget.isEditing) {
      final category = widget.category!
        ..title = titleController.text.trim()
        ..iconIndex = iconSelected
        ..color = selectedColor.toARGB32();
      if (!_hasLinkedTransactions) {
        category.type = selectedType;
      }

      context.read<CategoryBloc>().add(UpdateCategory(category));
      return;
    }

    context.read<CategoryBloc>().add(
          AddCategory(
            CategoryModel(
              title: titleController.text.trim(),
              iconIndex: iconSelected,
              color: selectedColor.toARGB32(),
              type: selectedType,
              cId: DateTime.now().millisecondsSinceEpoch.toString(),
            ),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final previewTitle = titleController.text.trim().isEmpty
        ? 'Category name'
        : titleController.text.trim();
    final isDark = MHelperFunctions.isDarkMode(context);

    return Scaffold(
      appBar: MAppBar(
        title: Text(
          widget.isEditing ? 'Edit Category' : 'Add Category',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(MSizes.defaultSpace),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Preview', style: _sectionLabelStyle(context)),
              const SizedBox(height: MSizes.sm),
              MTransactionTile(
                icon: getCategoryIcon(iconSelected),
                title: previewTitle,
                showPriceDate: false,
                iconBgColor: selectedColor,
                onTap: null,
              ),
              const SizedBox(height: MSizes.spaceBtwSections),
              MTextFormField(
                controller: titleController,
                label: 'Name',
                isRequired: true,
                hintText: 'e.g. Food, Travel',
                prefixIcon: Icons.category_rounded,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: (value) {
                  final trimmed = value?.trim() ?? '';
                  if (trimmed.isEmpty) {
                    return 'Please enter a category name';
                  }
                  final categoryState = context.read<CategoryBloc>().state;
                  final existingCategories = switch (categoryState) {
                    CategoryLoaded(:final categories) => categories,
                    CategorySuccess(:final categories) => categories,
                    _ => <CategoryModel>[],
                  };
                  final isDuplicate = existingCategories.any((c) {
                    if (widget.isEditing && c.cId == widget.category!.cId) {
                      return false;
                    }
                    return c.type == selectedType &&
                        c.title.trim().toLowerCase() == trimmed.toLowerCase();
                  });
                  if (isDuplicate) {
                    return 'A ${selectedType.name} category with this name already exists';
                  }
                  return null;
                },
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              Text('Type *', style: _sectionLabelStyle(context)),
              const SizedBox(height: MSizes.sm),
              Row(
                children: [
                  Expanded(
                    child: _TypeOption(
                      label: 'Income',
                      isSelected: selectedType == TransactionType.income,
                      color: Colors.green,
                      baseColor: isDark ? MColors.dark : MColors.light,
                      onTap: _hasLinkedTransactions
                          ? null
                          : () {
                              setState(
                                  () => selectedType = TransactionType.income);
                              if (titleController.text.trim().isNotEmpty) {
                                _formKey.currentState?.validate();
                              }
                            },
                    ),
                  ),
                  const SizedBox(width: MSizes.sm),
                  Expanded(
                    child: _TypeOption(
                      label: 'Expense',
                      isSelected: selectedType == TransactionType.expense,
                      color: Colors.red,
                      baseColor: isDark ? MColors.dark : MColors.light,
                      onTap: _hasLinkedTransactions
                          ? null
                          : () {
                              setState(
                                  () => selectedType = TransactionType.expense);
                              if (titleController.text.trim().isNotEmpty) {
                                _formKey.currentState?.validate();
                              }
                            },
                    ),
                  ),
                ],
              ),
              if (_hasLinkedTransactions) ...[
                const SizedBox(height: MSizes.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: MSizes.md,
                    vertical: MSizes.sm,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? MColors.darkSurfaceSubtle
                        : MColors.lightSurfaceSubtle,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? MColors.darkBorder : MColors.lightBorder,
                      width: 1.0,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.lock_outline,
                        size: 16,
                        color: isDark
                            ? MColors.darkInkTertiary
                            : MColors.lightInkSecondary,
                      ),
                      const SizedBox(width: MSizes.sm),
                      Expanded(
                        child: Text(
                          'Type cannot be changed while transactions use this category.',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: isDark
                                        ? MColors.darkInkTertiary
                                        : MColors.lightInkSecondary,
                                  ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: MSizes.spaceBtwItems),
              Text('Icon', style: _sectionLabelStyle(context)),
              const SizedBox(height: MSizes.sm),
              Container(
                height: 220,
                decoration: BoxDecoration(
                  color: isDark ? MColors.cardDark : MColors.cardLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark ? MColors.darkBorder : MColors.lightBorder,
                    width: 1.0,
                  ),
                ),
                padding: const EdgeInsets.all(MSizes.sm),
                child: Scrollbar(
                  controller: _iconGridController,
                  thumbVisibility: true,
                  child: GridView.builder(
                    controller: _iconGridController,
                    physics: const AlwaysScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 6,
                      mainAxisSpacing: MSizes.sm,
                      crossAxisSpacing: MSizes.sm,
                    ),
                    itemCount: categoryIcons.length,
                    itemBuilder: (context, index) {
                      final isSelected = iconSelected == index;

                      return GestureDetector(
                        onTap: () => setState(() => iconSelected = index),
                        child: Container(
                          decoration: BoxDecoration(
                            color: isSelected
                                ? selectedColor.withValues(alpha: 0.2)
                                : Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? selectedColor
                                  : (isDark
                                      ? MColors.darkBorder
                                      : MColors.lightBorder),
                              width: isSelected ? 2 : 0.8,
                            ),
                          ),
                          child: Center(
                            child: FaIcon(
                              FaIconData(categoryIcons[index]),
                              size: 18,
                              color: isSelected
                                  ? selectedColor
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: MSizes.spaceBtwItems),
              Text('Color', style: _sectionLabelStyle(context)),
              const SizedBox(height: MSizes.sm),
              Wrap(
                spacing: MSizes.sm,
                runSpacing: MSizes.sm,
                children: [
                  ...categoryColorSwatches.map((color) {
                    final isSelected =
                        selectedColor.toARGB32() == color.toARGB32();

                    return GestureDetector(
                      onTap: () => setState(() => selectedColor = color),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color:
                                isSelected ? Colors.white : Colors.transparent,
                            width: 3,
                          ),
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                        child: isSelected
                            ? const Icon(Icons.check,
                                color: Colors.white, size: 18)
                            : null,
                      ),
                    );
                  }),
                  GestureDetector(
                    onTap: _openCustomColorPicker,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey.shade400),
                        gradient: const LinearGradient(
                          colors: [
                            Colors.red,
                            Colors.orange,
                            Colors.green,
                            Colors.blue,
                          ],
                        ),
                      ),
                      child:
                          const Icon(Icons.add, color: Colors.white, size: 18),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: MSizes.spaceBtwSections),
              BlocListener<CategoryBloc, CategoryState>(
                listener: (context, state) {
                  if (state is CategorySuccess) {
                    if (widget.isEditing) {
                      context.read<TransactionBloc>().add(LoadTransaction());
                    }
                    MHelperFunctions.showSnackBar(
                      message: state.message,
                      context: context,
                      title: 'Success',
                      bgColor: Colors.green,
                      icon: Icons.check_circle,
                    );
                    Navigator.pop(context);
                  } else if (state is CategoryError) {
                    setState(() => isCategoryLoading = false);
                  }
                },
                child: MButton(
                  onTap: isCategoryLoading ? null : _submit,
                  width: double.infinity,
                  height: 50,
                  btnTitle: isCategoryLoading
                      ? widget.isEditing
                          ? 'Updating...'
                          : 'Adding...'
                      : widget.isEditing
                          ? 'Update category'
                          : 'Add category',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypeOption extends StatelessWidget {
  const _TypeOption({
    required this.label,
    required this.isSelected,
    required this.color,
    required this.baseColor,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final Color color;
  final Color baseColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = MHelperFunctions.isDarkMode(context);
    final surfaceColor =
        isDark ? MColors.darkSurfaceSubtle : MColors.lightSurfaceSubtle;
    final unselectedBorder =
        isDark ? MColors.darkBorder : MColors.lightBorder;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Opacity(
          opacity: onTap == null ? 0.55 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: isSelected ? color.withValues(alpha: 0.15) : surfaceColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected ? color : unselectedBorder,
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: isSelected
                          ? color
                          : (isDark
                              ? MColors.darkInkPrimary
                              : MColors.lightInkPrimary),
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
