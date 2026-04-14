import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:record/record.dart';

import 'package:uuid/uuid.dart';
import 'package:voice_expense_tracker/core/result/result.dart';
import 'package:voice_expense_tracker/domain/models/expense.dart';
import 'package:voice_expense_tracker/domain/services/voice_service.dart';
import 'package:voice_expense_tracker/domain/services/parsing_service.dart';
import 'package:voice_expense_tracker/data/repositories/expense_repository.dart';

class VoiceInputState {
  const VoiceInputState({
    this.isRecording = false,
    this.isParsing = false,
    this.amplitude = 0.0,
    this.recordedFilePath,
    this.lastLoggedExpense,
    this.error,
  });

  final bool isRecording;
  final bool isParsing;
  final double amplitude;
  final String? recordedFilePath;
  final Expense? lastLoggedExpense;
  final String? error;

  VoiceInputState copyWith({
    bool? isRecording,
    bool? isParsing,
    double? amplitude,
    String? recordedFilePath,
    Expense? lastLoggedExpense,
    String? error,
  }) {
    return VoiceInputState(
      isRecording: isRecording ?? this.isRecording,
      isParsing: isParsing ?? this.isParsing,
      amplitude: amplitude ?? this.amplitude,
      recordedFilePath: recordedFilePath ?? this.recordedFilePath,
      lastLoggedExpense: lastLoggedExpense ?? this.lastLoggedExpense,
      error: error,
    );
  }
}

final voiceInputProvider = NotifierProvider<VoiceInputNotifier, VoiceInputState>(() {
  return VoiceInputNotifier();
});

class VoiceInputNotifier extends Notifier<VoiceInputState> {
  StreamSubscription<Amplitude>? _amplitudeSubscription;
  VoiceService get _voiceService => ref.read(voiceServiceProvider);
  ParsingService get _parsingService => ref.read(parsingServiceProvider);
  ExpenseRepository get _expenseRepository => ref.read(expenseRepositoryProvider);

  @override
  VoiceInputState build() {
    ref.onDispose(() {
      _amplitudeSubscription?.cancel();
    });
    return const VoiceInputState();
  }

  Future<void> toggleRecording() async {
    if (state.isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    // 1. Request Permission
    final permResult = await _voiceService.requestPermission();
    if (permResult is Failure) {
      state = state.copyWith(error: permResult.errorOrNull?.message ?? 'Permission denied');
      return;
    }

    // 2. Start Recording
    final startResult = await _voiceService.startRecording();
    if (startResult is Failure) {
      state = state.copyWith(error: startResult.errorOrNull?.message ?? 'Failed to start recording');
      return;
    }

    state = state.copyWith(isRecording: true, error: null);

    // 3. Listen to Amplitude to power the UI animations
    _amplitudeSubscription?.cancel();
    _amplitudeSubscription = _voiceService.getAmplitudeStream().listen((ampInfo) {
      // Typically, dB ranges from -160 (silence) to 0 (loudest). 
      // We normalize a working range (e.g. -40 to 0) to 0.0 -> 1.0 for UI scaling
      const double minDb = -40.0;
      double normalized = (ampInfo.current + minDb.abs()) / minDb.abs();
      normalized = normalized.clamp(0.0, 1.0);
      
      state = state.copyWith(amplitude: normalized);
    });
  }

  Future<void> _stopRecording() async {
    _amplitudeSubscription?.cancel();
    
    final stopResult = await _voiceService.stopRecording();
    
    if (stopResult is Success<String>) {
      state = state.copyWith(
        isRecording: false,
        amplitude: 0.0,
        recordedFilePath: stopResult.value,
        error: null,
      );
      
      // Auto-trigger parsing
      await _processVoiceInput(stopResult.value);
    } else if (stopResult is Failure) {
      state = state.copyWith(
        isRecording: false,
        amplitude: 0.0,
        error: stopResult.errorOrNull?.message ?? 'Failed to stop recording',
      );
    }
  }

  Future<void> submitText(String text) async {
    if (text.trim().isEmpty) return;
    await _processTextInput(text);
  }

  Future<void> _processVoiceInput(String filePath) async {
    state = state.copyWith(isParsing: true, error: null);
    
    final result = await _parsingService.parseVoice(filePath);
    await _handleParsedResult(result);
  }

  Future<void> _processTextInput(String text) async {
    state = state.copyWith(isParsing: true, error: null);
    
    final result = await _parsingService.parseText(text);
    await _handleParsedResult(result);
  }

  Future<void> _handleParsedResult(Result<ParsedExpense> result) async {
    if (result is Success<ParsedExpense>) {
      final parsed = result.value;
      
      final expense = Expense(
        id: const Uuid().v4(),
        amount: parsed.amount,
        currency: parsed.currency,
        category: parsed.category,
        date: DateTime.now(),
        note: parsed.note,
      );

      final saveResult = await _expenseRepository.addExpense(expense);
      
      if (saveResult is Success<Expense>) {
        state = state.copyWith(
          isParsing: false,
          lastLoggedExpense: saveResult.value,
          recordedFilePath: null, // Clear path after success
        );
      } else {
        state = state.copyWith(
          isParsing: false,
          error: (saveResult as Failure).errorOrNull?.message ?? 'Failed to save expense',
        );
      }
    } else {
      state = state.copyWith(
        isParsing: false,
        error: (result as Failure).errorOrNull?.message ?? 'Failed to parse expense',
      );
    }
  }
}
