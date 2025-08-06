import 'package:cloud_firestore/cloud_firestore.dart';

class Bill {
  final String id;
  final String name;
  final double amount;
  final DateTime dueDate;
  final String category;
  final bool isPaid;
  final String frequency;
  final String notes;
  final DateTime createdAt;
  final DateTime? paidAt;

  Bill({
    required this.id,
    required this.name,
    required this.amount,
    required this.dueDate,
    required this.category,
    required this.isPaid,
    required this.frequency,
    required this.notes,
    required this.createdAt,
    this.paidAt,
  });

  factory Bill.fromMap(Map<String, dynamic> map) {
    return Bill(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      dueDate: map['dueDate'] is Timestamp 
          ? (map['dueDate'] as Timestamp).toDate()
          : DateTime.now(),
      category: map['category'] ?? '',
      isPaid: map['isPaid'] ?? false,
      frequency: map['frequency'] ?? 'monthly',
      notes: map['notes'] ?? '',
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      paidAt: map['paidAt'] is Timestamp 
          ? (map['paidAt'] as Timestamp).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'amount': amount,
      'dueDate': Timestamp.fromDate(dueDate),
      'category': category,
      'isPaid': isPaid,
      'frequency': frequency,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'paidAt': paidAt != null ? Timestamp.fromDate(paidAt!) : null,
    };
  }

  // Computed properties
  bool get isOverdue {
    return !isPaid && dueDate.isBefore(DateTime.now());
  }

  bool get isDueSoon {
    final now = DateTime.now();
    final threeDaysFromNow = now.add(const Duration(days: 3));
    return !isPaid && dueDate.isBefore(threeDaysFromNow) && dueDate.isAfter(now);
  }

  bool get isRecurring {
    return frequency != 'one-time';
  }

  int get daysUntilDue {
    final now = DateTime.now();
    return dueDate.difference(now).inDays;
  }

  Bill copyWith({
    String? id,
    String? name,
    double? amount,
    DateTime? dueDate,
    String? category,
    bool? isPaid,
    String? frequency,
    String? notes,
    DateTime? createdAt,
    DateTime? paidAt,
  }) {
    return Bill(
      id: id ?? this.id,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      isPaid: isPaid ?? this.isPaid,
      frequency: frequency ?? this.frequency,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt ?? this.paidAt,
    );
  }
}