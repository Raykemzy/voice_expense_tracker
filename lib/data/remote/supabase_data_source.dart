import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:voice_expense_tracker/domain/models/expense.dart';
import 'package:voice_expense_tracker/core/errors/app_errors.dart';
import 'remote_data_source.dart';

/// Supabase implementation of the [RemoteDataSource].
class SupabaseDataSource implements RemoteDataSource {
  SupabaseDataSource({
    required this.supabase,
    required this.url,
    required this.anonKey,
  });
  
  final SupabaseClient supabase;
  final String url;
  final String anonKey;
  
  static const String _table = 'expenses';

  @override
  Future<String> syncExpense(Expense expense) async {
    try {
      final payload = {
        'local_id': expense.id,
        'amount': expense.amount,
        'currency': expense.currency,
        'category': expense.category,
        'date': expense.date.toIso8601String(),
        'note': expense.note,
        'is_planned': expense.isPlanned,
      };

      final response = await supabase
          .from(_table)
          .upsert(
            payload,
            onConflict: 'local_id',
          )
          .select('id')
          .single();

      return response['id'].toString();
    } on PostgrestException catch (e) {
      throw ServerError(statusCode: int.tryParse(e.code ?? '500') ?? 500, message: e.message);
    } catch (e) {
      throw NetworkError(message: 'Failed to sync expense to Supabase', cause: e);
    }
  }

  @override
  Future<Map<String, String>> syncExpenses(List<Expense> expenses) async {
    if (expenses.isEmpty) return {};
    
    try {
      final payload = expenses.map((e) => {
        'local_id': e.id,
        'amount': e.amount,
        'currency': e.currency,
        'category': e.category,
        'date': e.date.toIso8601String(),
        'note': e.note,
        'is_planned': e.isPlanned,
      }).toList();

      final response = await supabase
          .from(_table)
          .upsert(
            payload,
            onConflict: 'local_id',
          )
          .select('local_id, id');

      final result = <String, String>{};
      for (final row in response) {
        result[row['local_id'] as String] = row['id'].toString();
      }
      return result;
    } on PostgrestException catch (e) {
      throw ServerError(statusCode: int.tryParse(e.code ?? '500') ?? 500, message: e.message);
    } catch (e) {
      throw NetworkError(message: 'Failed to bulk sync expenses to Supabase', cause: e);
    }
  }

  @override
  Future<void> deleteExpense(String remoteId) async {
    try {
      await supabase.from(_table).delete().eq('id', remoteId);
    } on PostgrestException catch (e) {
      throw ServerError(statusCode: int.tryParse(e.code ?? '500') ?? 500, message: e.message);
    } catch (e) {
      throw NetworkError(message: 'Failed to delete remote expense', cause: e);
    }
  }

  @override
  Future<ParsedExpense> processExpense({String? filePath, String? text}) async {
    try {
      final functionUrl = '$url/functions/v1/process-expense';
      final headers = {
        'Authorization': 'Bearer $anonKey',
        'apikey': anonKey,
      };

      http.Response response;

      if (filePath != null) {
        // Multipart request for audio
        final request = http.MultipartRequest('POST', Uri.parse(functionUrl))
          ..headers.addAll(headers)
          ..files.add(await http.MultipartFile.fromPath('file', filePath));
        
        final streamedResponse = await request.send();
        response = await http.Response.fromStream(streamedResponse);
      } else if (text != null) {
        // JSON request for manual text
        response = await http.post(
          Uri.parse(functionUrl),
          headers: {...headers, 'Content-Type': 'application/json'},
          body: jsonEncode({'text': text}),
        );
      } else {
        throw const ParseError(message: 'Neither filePath nor text provided to processExpense');
      }

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw ParseError(message: errorData['error'] ?? 'Edge function failed');
      }

      final data = jsonDecode(response.body);
      final expenseData = data['expense'];

      return ParsedExpense(
        amount: (expenseData['amount'] as num).toDouble(),
        currency: expenseData['currency'] as String,
        category: expenseData['category'] as String,
        note: expenseData['note'] as String?,
      );
    } catch (e) {
      if (e is AppError) rethrow;
      throw ParseError(message: 'Failed to process expense', cause: e);
    }
  }
}
