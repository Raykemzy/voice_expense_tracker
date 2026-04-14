/// Represents the synchronization state of an expense.
enum SyncStatus {
  /// Waiting to be synced to the remote server.
  pending,
  
  /// Successfully synced to the remote server.
  synced,
  
  /// Sync failed (needs retry).
  failed,
}

/// The core domain entity representing an expense.
class Expense {
  Expense({
    required this.id,
    required this.amount,
    required this.currency,
    required this.category,
    required this.date,
    this.note,
    this.isPlanned = false,
    this.syncStatus = SyncStatus.pending,
    this.remoteId,
    this.lastModifiedAt,
  }) {
    lastModifiedAt ??= DateTime.now();
  }

  /// Local unique identifier (UUID).
  final String id;

  /// The expense amount.
  final double amount;

  /// Currency code (e.g., 'NGN', 'USD').
  final String currency;

  /// Category (e.g., 'Transport', 'Food').
  final String category;

  /// The date and time the expense occurred.
  final DateTime date;

  /// Optional note or description.
  final String? note;

  /// Whether this was a planned/budgeted expense.
  final bool isPlanned;

  /// The current synchronization status with Supabase.
  final SyncStatus syncStatus;

  /// The remote ID assigned by Supabase (if synced).
  final String? remoteId;

  /// Timestamp of the last local update, used for conflict resolution.
  DateTime? lastModifiedAt;

  Expense copyWith({
    String? id,
    double? amount,
    String? currency,
    String? category,
    DateTime? date,
    String? note,
    bool? isPlanned,
    SyncStatus? syncStatus,
    String? remoteId,
    DateTime? lastModifiedAt,
  }) {
    return Expense(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      category: category ?? this.category,
      date: date ?? this.date,
      note: note ?? this.note,
      isPlanned: isPlanned ?? this.isPlanned,
      syncStatus: syncStatus ?? this.syncStatus,
      remoteId: remoteId ?? this.remoteId,
      lastModifiedAt: lastModifiedAt ?? this.lastModifiedAt,
    );
  }
}

/// A lightweight model returned by the LLM parser.
class ParsedExpense {
  const ParsedExpense({
    required this.amount,
    required this.currency,
    required this.category,
    this.note,
  });

  final double amount;
  final String currency;
  final String category;
  final String? note;
}
