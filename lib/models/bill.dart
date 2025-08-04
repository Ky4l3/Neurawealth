import 'package:cloud_firestore/cloud_firestore.dart';

class Bill {
  final String id;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String category;
  final bool isRecurring;
  final bool isPaid;
  final String? description;
  final DateTime createdAt;

  Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.category,
    required this.isRecurring,
    this.isPaid = false,
    this.description,
    required this.createdAt,
  });

  bool get isOverdue => dueDate.isBefore(DateTime.now()) && !isPaid;
  bool get isDueSoon => dueDate.difference(DateTime.now()).inDays <= 3 && !isPaid;
  int get daysUntilDue => dueDate.difference(DateTime.now()).inDays;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'dueDate': Timestamp.fromDate(dueDate),
      'category': category,
      'isRecurring': isRecurring,
      'isPaid': isPaid,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Bill.fromMap(Map<String, dynamic> map) {
    return Bill(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      dueDate: (map['dueDate'] as Timestamp).toDate(),
      category: map['category'] ?? '',
      isRecurring: map['isRecurring'] ?? false,
      isPaid: map['isPaid'] ?? false,
      description: map['description'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  Bill copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? dueDate,
    String? category,
    bool? isRecurring,
    bool? isPaid,
    String? description,
    DateTime? createdAt,
  }) {
    return Bill(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      isRecurring: isRecurring ?? this.isRecurring,
      isPaid: isPaid ?? this.isPaid,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}