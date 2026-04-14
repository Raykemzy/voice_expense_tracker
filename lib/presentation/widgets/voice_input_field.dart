import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:voice_expense_tracker/core/extensions/context_extension.dart';
import 'package:voice_expense_tracker/core/theme/app_theme.dart';
import 'package:voice_expense_tracker/presentation/widgets/example_phrase_strip.dart';
import 'package:voice_expense_tracker/presentation/widgets/pulse_mic_button.dart';

class VoiceInputField extends StatelessWidget {
  const VoiceInputField({
    super.key,
    required this.isRecording,
    required this.amplitude,
    required this.onToggleRecording,
  });

  final bool isRecording;
  final double amplitude;
  final VoidCallback onToggleRecording;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Mic Button (Placeholder for the animated version to be built)
        PulseMicButton(
          isRecording: isRecording,
          amplitude: amplitude,
          onToggle: onToggleRecording,
        ),
        
        const SizedBox(height: AppSpacing.xxl),
        
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: isRecording
            ? Text(
                'Listening...',
                key: const ValueKey('listening'),
                style: context.textTheme.titleMedium?.copyWith(
                  color: AppColors.accent,
                ),
              )
            : const ExamplePhraseStrip(key: ValueKey('examples')),
        ),
      ],
    );
  }
}
