import 'dart:async';
import 'package:flutter/material.dart';


import 'package:voice_expense_tracker/core/extensions/context_extension.dart';

/// A strip displaying rotating examples of what to say.
class ExamplePhraseStrip extends StatefulWidget {
  const ExamplePhraseStrip({super.key});

  @override
  State<ExamplePhraseStrip> createState() => _ExamplePhraseStripState();
}

class _ExamplePhraseStripState extends State<ExamplePhraseStrip> {
  final List<String> _phrases = [
    '"Bought coffee for 1,500 NGN"',
    '"Spent 5k on transport"',
    '"Paid 20 dollars for lunch yesterday"',
    '"Groceries 12,000"',
  ];
  
  int _currentIndex = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startRotation();
  }

  void _startRotation() {
    _timer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % _phrases.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      child: Text(
        _phrases[_currentIndex],
        key: ValueKey<int>(_currentIndex),
        style: context.textTheme.bodyMedium?.copyWith(
          color: context.textTheme.bodySmall?.color,
          fontStyle: FontStyle.italic,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
