import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Category {
  final String id;
  final String name;
  final double budget;
  final Color color;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    required this.budget,
    required this.color,
    required this.createdAt,
  });

  Category copyWith({
    String? id,
    String? name,
    double? budget,
    Color? color,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      budget: budget ?? this.budget,
      color: color ?? this.color,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'budget': budget,
      'color': color.value,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      budget: (map['budget'] ?? 0.0).toDouble(),
      color: Color(map['color'] ?? 0xFF000000),
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}