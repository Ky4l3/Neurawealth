import 'package:cloud_firestore/cloud_firestore.dart';

class Insight {
  final String id;
  final String title;
  final String description;
  final String category;
  final String type; // 'tip', 'warning', 'suggestion', 'achievement'
  final DateTime createdAt;
  final bool isRead;
  final Map<String, dynamic>? data;

  Insight({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.type,
    required this.createdAt,
    this.isRead = false,
    this.data,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'type': type,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
      'data': data,
    };
  }

  factory Insight.fromMap(Map<String, dynamic> map) {
    return Insight(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      type: map['type'] ?? '',
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      isRead: map['isRead'] ?? false,
      data: map['data'] as Map<String, dynamic>?,
    );
  }

  Insight copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? type,
    DateTime? createdAt,
    bool? isRead,
    Map<String, dynamic>? data,
  }) {
    return Insight(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      type: type ?? this.type,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      data: data ?? this.data,
    );
  }
} 