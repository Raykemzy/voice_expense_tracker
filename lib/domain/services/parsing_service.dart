import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voice_expense_tracker/core/result/result.dart';
import 'package:voice_expense_tracker/data/remote/remote_data_source.dart';
import 'package:voice_expense_tracker/domain/models/expense.dart';

import 'package:voice_expense_tracker/data/repositories/expense_repository.dart';

/// Provider for the parsing service.
final parsingServiceProvider = Provider<ParsingService>((ref) {
  final remote = ref.watch(remoteDataSourceProvider);
  return ParsingService(remote);
});

/// Service that orchestrates the conversion of raw audio or text into structured expenses.
class ParsingService {
  ParsingService(this._remoteDataSource);

  final RemoteDataSource _remoteDataSource;

  /// Sends a voice recording file path to the backend for transcription and parsing.
  Future<Result<ParsedExpense>> parseVoice(String filePath) async {
    try {
      final parsed = await _remoteDataSource.processExpense(filePath: filePath);
      return Success(parsed);
    } catch (e) {
      return Failure(e as dynamic); // Cast to AppError if it is one, or handled in data source
    }
  }

  /// Sends raw text to the backend for AI parsing.
  Future<Result<ParsedExpense>> parseText(String text) async {
    try {
      final parsed = await _remoteDataSource.processExpense(text: text);
      return Success(parsed);
    } catch (e) {
      return Failure(e as dynamic);
    }
  }
}
