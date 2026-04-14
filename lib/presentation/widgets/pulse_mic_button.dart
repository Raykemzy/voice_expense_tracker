import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:voice_expense_tracker/core/theme/app_theme.dart';

class PulseMicButton extends StatefulWidget {
  const PulseMicButton({
    super.key,
    required this.isRecording,
    required this.amplitude,
    required this.onToggle,
  });

  final bool isRecording;
  final double amplitude; // 0.0 to 1.0 from voice service
  final VoidCallback onToggle;

  @override
  State<PulseMicButton> createState() => _PulseMicButtonState();
}

class _PulseMicButtonState extends State<PulseMicButton> with SingleTickerProviderStateMixin {
  late final AnimationController _rippleController;

  @override
  void initState() {
    super.initState();
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    if (widget.isRecording) {
      _rippleController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant PulseMicButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRecording && !oldWidget.isRecording) {
      _rippleController.repeat();
    } else if (!widget.isRecording && oldWidget.isRecording) {
      _rippleController.stop();
      _rippleController.reset();
    }
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onToggle,
      child: AnimatedBuilder(
        animation: _rippleController,
        builder: (context, child) {
          // Dynamic scale based on voice amplitude + idle mic
          // When recording, base scale expands slightly with voice volume
          final targetScale = widget.isRecording ? 1.0 + (widget.amplitude * 0.2) : 1.0;

          // The ripple continues outward when recording
          final rippleScale = 1.0 + (_rippleController.value * 1.5); // Grows to 2.5x
          final rippleOpacity = 1.0 - _rippleController.value;

          return SizedBox(
            width: 180,
            height: 180,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Ripple Ring
                if (widget.isRecording)
                  Transform.scale(
                    scale: rippleScale,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accent.withValues(alpha: rippleOpacity * 0.5),
                          width: 2,
                        ),
                        color: AppColors.accent.withValues(alpha: rippleOpacity * 0.2),
                      ),
                    ),
                  ),

                // Core Button
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 1.0, end: targetScale),
                  duration: const Duration(milliseconds: 100), // Quick react to amplitude
                  curve: Curves.easeOutQuad,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: widget.isRecording ? AppColors.accentDark : AppColors.accent,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.accent.withValues(alpha: 0.3),
                              blurRadius: widget.isRecording ? 30 : 15,
                              spreadRadius: widget.isRecording ? 10 : 0,
                            )
                          ],
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: const Icon(
                    CupertinoIcons.mic_solid,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
