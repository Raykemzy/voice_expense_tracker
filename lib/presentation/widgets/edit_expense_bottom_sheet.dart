import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_expense_tracker/core/constants/app_constants.dart';
import 'package:voice_expense_tracker/core/extensions/context_extension.dart';
import 'package:voice_expense_tracker/core/theme/app_theme.dart';
import 'package:voice_expense_tracker/domain/models/expense.dart';

class EditExpenseBottomSheet extends ConsumerStatefulWidget {
  const EditExpenseBottomSheet({
    super.key,
    required this.expense,
  });

  final Expense expense;

  static Future<Expense?> show(BuildContext context, Expense expense) {
    return showModalBottomSheet<Expense>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => EditExpenseBottomSheet(expense: expense),
    );
  }

  @override
  ConsumerState<EditExpenseBottomSheet> createState() => _EditExpenseBottomSheetState();
}

class _EditExpenseBottomSheetState extends ConsumerState<EditExpenseBottomSheet> {
  late TextEditingController _amountController;
  late TextEditingController _noteController;
  late String _category;
  late bool _isPlanned;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.expense.amount.toStringAsFixed(0));
    _noteController = TextEditingController(text: widget.expense.note ?? '');
    _category = widget.expense.category;
    _isPlanned = widget.expense.isPlanned;

    // Ensure category is valid in case AI returned something weird
    if (!AppConstants.categories.contains(_category)) {
      _category = "Others";
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _save() {
    final amount = double.tryParse(_amountController.text) ?? widget.expense.amount;
    final updated = widget.expense.copyWith(
      amount: amount,
      category: _category,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      isPlanned: _isPlanned,
    );
    Navigator.pop(context, updated);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.lg + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          
          Text(
            'Edit Expense',
            style: context.textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xl),

          // Amount Field
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: context.textTheme.displayLarge?.copyWith(
              color: AppColors.accent,
              fontSize: 48,
            ),
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              prefixText: '${widget.expense.currency} ',
              prefixStyle: context.textTheme.headlineMedium?.copyWith(color: AppColors.accent),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              fillColor: Colors.transparent,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Category Selector
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(labelText: 'Category'),
            items: AppConstants.categories.map((cat) {
              return DropdownMenuItem(
                value: cat,
                child: Text(cat),
              );
            }).toList(),
            onChanged: (val) => setState(() => _category = val!),
          ),
          const SizedBox(height: AppSpacing.md),

          // Note Field
          TextField(
            controller: _noteController,
            decoration: const InputDecoration(
              labelText: 'Note',
              hintText: 'What was this for?',
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Planned Toggle
          SwitchListTile(
            title: Text('Was this planned?', style: context.textTheme.bodyLarge),
            value: _isPlanned,
            activeThumbColor: AppColors.accent,
            onChanged: (val) => setState(() => _isPlanned = val),
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: AppSpacing.xl),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: ElevatedButton(
                  onPressed: _save,
                  child: const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
