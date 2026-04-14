import 'package:hive/hive.dart';
import 'package:voice_expense_tracker/domain/models/expense.dart';

/// A manual type adapter for the [Expense] domain model.
/// We map the fields directly to a map representation for storing in Hive.
class ExpenseTypeAdapter extends TypeAdapter<Expense> {
  @override
  final int typeId = 0;

  @override
  Expense read(BinaryReader reader) {
    final map = reader.readMap();
    return Expense(
      id: map['id'] as String,
      amount: map['amount'] as double,
      currency: map['currency'] as String,
      category: map['category'] as String,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      note: map['note'] as String?,
      isPlanned: map['isPlanned'] as bool? ?? false,
      syncStatus: SyncStatus.values.firstWhere(
        (e) => e.name == map['syncStatus'],
        orElse: () => SyncStatus.pending,
      ),
      remoteId: map['remoteId'] as String?,
      lastModifiedAt: map['lastModifiedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastModifiedAt'] as int)
          : null,
    );
  }

  @override
  void write(BinaryWriter writer, Expense obj) {
    writer.writeMap({
      'id': obj.id,
      'amount': obj.amount,
      'currency': obj.currency,
      'category': obj.category,
      'date': obj.date.millisecondsSinceEpoch,
      'note': obj.note,
      'isPlanned': obj.isPlanned,
      'syncStatus': obj.syncStatus.name,
      'remoteId': obj.remoteId,
      'lastModifiedAt': obj.lastModifiedAt?.millisecondsSinceEpoch,
    });
  }
}
