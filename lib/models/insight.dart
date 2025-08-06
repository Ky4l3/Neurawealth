import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Insight {
  final String id;
  final String title;
  final String description;
  final String category;
  final DateTime createdAt;
  final bool isRead;
  final String actionText;
  final String actionUrl;
  final String type;

  Insight({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.createdAt,
    required this.isRead,
    required this.actionText,
    required this.actionUrl,
    required this.type,
  });

  Insight copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? createdAt,
    bool? isRead,
    String? actionText,
    String? actionUrl,
    String? type,
  }) {
    return Insight(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      actionText: actionText ?? this.actionText,
      actionUrl: actionUrl ?? this.actionUrl,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
      'actionText': actionText,
      'actionUrl': actionUrl,
      'type': type,
    };
  }

  factory Insight.fromMap(Map<String, dynamic> map) {
    return Insight(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      isRead: map['isRead'] ?? false,
      actionText: map['actionText'] ?? '',
      actionUrl: map['actionUrl'] ?? '',
      type: map['type'] ?? '',
    );
  }
} 