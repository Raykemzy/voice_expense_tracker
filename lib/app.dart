import 'package:flutter/material.dart';
import 'package:voice_expense_tracker/core/theme/app_theme.dart';
import 'package:voice_expense_tracker/presentation/screens/voice_input_screen.dart';

class VoiceExpenseApp extends StatelessWidget {
  const VoiceExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VoiceTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const VoiceInputScreen(),
    );
  }
}
