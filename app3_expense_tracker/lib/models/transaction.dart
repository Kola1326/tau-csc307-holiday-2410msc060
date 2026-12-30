enum TransactionType { income, expense }

const List<String> kCategories = ['Food', 'Transport', 'Data', 'Other'];

class Transaction {
  final String id;
  final String title;
  final int amountKobo;
  final String category;
  final DateTime date;
  final TransactionType type;

  const Transaction({
    required this.id,
    required this.title,
    required this.amountKobo,
    required this.category,
    required this.date,
    required this.type,
  });

  /// A null filter means "All".
  bool matches(String? categoryFilter, TransactionType? typeFilter) =>
      (categoryFilter == null || category == categoryFilter) &&
      (typeFilter == null || type == typeFilter);
}

int totalFor(List<Transaction> items, TransactionType type) => items
    .where((t) => t.type == type)
    .fold(0, (sum, t) => sum + t.amountKobo);
