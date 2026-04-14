import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:voice_expense_tracker/core/extensions/context_extension.dart';
import 'package:voice_expense_tracker/core/theme/app_theme.dart';

class TextInputField extends StatefulWidget {
  const TextInputField({
    super.key,
    required this.onSubmit,
  });

  final ValueChanged<String> onSubmit;

  @override
  State<TextInputField> createState() => _TextInputFieldState();
}

class _TextInputFieldState extends State<TextInputField> {
  final TextEditingController _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: context.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: TextField(
            controller: _textController,
            maxLines: 3,
            minLines: 1,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: 'Type your expense (e.g. 5k for lunch)',
              contentPadding: const EdgeInsets.all(AppSpacing.lg),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              suffixIcon: IconButton(
                icon: const Icon(CupertinoIcons.paperplane_fill, color: AppColors.accent),
                onPressed: _submit,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          'Voice input requires internet',
          style: context.textTheme.bodySmall,
        )
      ],
    );
  }

  void _submit() {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    
    widget.onSubmit(text);
    _textController.clear();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }
}
