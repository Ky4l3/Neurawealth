class Bill {
  final String id;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String category;
  final bool isRecurring;

  Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.category,
    required this.isRecurring,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'amount': amount,
    'dueDate': dueDate.toIso8601String(),
    'category': category,
    'isRecurring': isRecurring,
  };

  factory Bill.fromMap(Map<String, dynamic> map) => Bill(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    amount: (map['amount'] ?? 0.0).toDouble(),
    dueDate: DateTime.parse(map['dueDate']),
    category: map['category'] ?? '',
    isRecurring: map['isRecurring'] ?? false,
  );
}