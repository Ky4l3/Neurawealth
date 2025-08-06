import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Pot {
  final String id;
  final String name;
  final Color color;
  final double targetAmount;
  final double currentAmount;
  final DateTime createdAt;
  final DateTime? targetDate;
  final String description;

  Pot({
    required this.id,
    required this.name,
    required this.color,
    required this.targetAmount,
    required this.currentAmount,
    required this.createdAt,
    this.targetDate,
    this.description = '',
  });

  double get progressPercentage => targetAmount > 0 ? (currentAmount / targetAmount) * 100 : 0.0;
  bool get isCompleted => currentAmount >= targetAmount;
  double get remainingAmount => targetAmount - currentAmount;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'color': color.value,
      'targetAmount': targetAmount,
      'currentAmount': currentAmount,
      'createdAt': Timestamp.fromDate(createdAt),
      'targetDate': targetDate != null ? Timestamp.fromDate(targetDate!) : null,
      'description': description,
    };
  }

  factory Pot.fromMap(Map<String, dynamic> map) {
    return Pot(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      color: Color(map['color'] ?? Colors.blue.value),
      targetAmount: (map['targetAmount'] ?? 0.0).toDouble(),
      currentAmount: (map['currentAmount'] ?? 0.0).toDouble(),
      createdAt: map['createdAt'] is Timestamp 
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      targetDate: map['targetDate'] is Timestamp 
          ? (map['targetDate'] as Timestamp).toDate()
          : null,
      description: map['description'] ?? '',
    );
  }

  Pot copyWith({
    String? id,
    String? name,
    Color? color,
    double? targetAmount,
    double? currentAmount,
    DateTime? createdAt,
    DateTime? targetDate,
    String? description,
  }) {
    return Pot(
      id: id ?? this.id,
      name: name ?? this.name,
      color: color ?? this.color,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      createdAt: createdAt ?? this.createdAt,
      targetDate: targetDate ?? this.targetDate,
      description: description ?? this.description,
    );
  }
} 