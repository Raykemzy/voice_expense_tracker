import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:voice_expense_tracker/core/extensions/context_extension.dart';
import 'package:voice_expense_tracker/core/network/network_info.dart';
import 'package:voice_expense_tracker/core/theme/app_theme.dart';
import 'package:voice_expense_tracker/presentation/providers/voice_input_provider.dart';
import 'package:voice_expense_tracker/presentation/widgets/text_input_field.dart';
import 'package:voice_expense_tracker/presentation/widgets/voice_input_field.dart';
import 'package:voice_expense_tracker/presentation/widgets/edit_expense_bottom_sheet.dart';
import 'package:voice_expense_tracker/data/repositories/expense_repository.dart';

class VoiceInputScreen extends ConsumerStatefulWidget {
  const VoiceInputScreen({super.key});

  @override
  ConsumerState<VoiceInputScreen> createState() => _VoiceInputScreenState();
}

class _VoiceInputScreenState extends ConsumerState<VoiceInputScreen> {

  @override
  Widget build(BuildContext context) {
    // Check connectivity for offline mode
    final isOnline = ref.watch(connectivityProvider).valueOrNull ?? true;
    
    // Voice Input State
    final voiceState = ref.watch(voiceInputProvider);
    
    // Listen for completion or errors
    ref.listen(voiceInputProvider, (previous, current) {
      if (current.error != null && current.error != previous?.error) {
        context.showError(current.error!);
      }
      
      if (current.lastLoggedExpense != null && 
          current.lastLoggedExpense != previous?.lastLoggedExpense) {
        final expense = current.lastLoggedExpense!;
        context.showSuccess(
          'Logged ${expense.currency}${expense.amount.toStringAsFixed(0)} in ${expense.category}',
          actionLabel: 'Edit',
          onAction: () async {
            final updated = await EditExpenseBottomSheet.show(context, expense);
            if (updated != null) {
              final result = await ref.read(expenseRepositoryProvider).updateExpense(updated);
              if (result.isSuccess && mounted) {
                context.showSuccess('Updated successfully');
              }
            }
          },
        );
      }
    });

    return Stack(
      children: [
        Scaffold(
          body: SafeArea(
            child: SizedBox(
              width: double.infinity,
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.xxl),
    
                  // Header
                  Text('VoiceTrack', style: context.textTheme.displayLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    isOnline
                        ? 'What did you spend on?'
                        : 'Offline. Transactions will sync later.',
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: isOnline
                          ? context.colorScheme.onSurfaceVariant
                          : AppColors.warning,
                    ),
                  ),
    
                  const Spacer(flex: 2),
    
                  // Dynamic Input Area
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: isOnline
                        ? VoiceInputField(
                            key: const ValueKey('voice'),
                            isRecording: voiceState.isRecording,
                            amplitude: voiceState.amplitude,
                            onToggleRecording: _toggleRecording,
                          )
                        : TextInputField(
                            key: const ValueKey('text'),
                            onSubmit: _submitText,
                          ),
                  ),
    
                  const Spacer(flex: 3),
    
                  // Ledger shortcut
                  TextButton.icon(
                    onPressed: () {
                      // TODO: Navigate to ledger
                    },
                    icon: const Icon(
                      CupertinoIcons.square_list,
                      color: AppColors.accent,
                    ),
                    label: Text(
                      'View Ledger',
                      style: context.textTheme.labelLarge?.copyWith(
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
        ),
        
        // Parsing Overlay
        if (voiceState.isParsing)
          Positioned.fill(
            child: Container(
              color: Colors.black.withValues(alpha: 0.1), // Subtle dim
              child: Center(
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.lg)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(color: AppColors.accent),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Analyzing...',
                          style: context.textTheme.headlineSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _toggleRecording() {
    ref.read(voiceInputProvider.notifier).toggleRecording();
  }

  void _submitText(String text) {
    ref.read(voiceInputProvider.notifier).submitText(text);
  }
}
