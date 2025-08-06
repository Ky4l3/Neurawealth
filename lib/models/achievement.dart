import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int pointsReward;
  final bool isUnlocked;
  final DateTime? unlockedAt;
  final String category;
  final int progress;
  final int target;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.pointsReward,
    required this.isUnlocked,
    this.unlockedAt,
    required this.category,
    this.progress = 0,
    this.target = 1,
  });

  // Computed properties
  int get points => pointsReward;
  double get progressPercentage => target > 0 ? (progress / target) * 100 : 0.0;

  Achievement copyWith({
    String? id,
    String? title,
    String? description,
    String? icon,
    int? pointsReward,
    bool? isUnlocked,
    DateTime? unlockedAt,
    String? category,
    int? progress,
    int? target,
  }) {
    return Achievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      icon: icon ?? this.icon,
      pointsReward: pointsReward ?? this.pointsReward,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      category: category ?? this.category,
      progress: progress ?? this.progress,
      target: target ?? this.target,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'icon': icon,
      'pointsReward': pointsReward,
      'isUnlocked': isUnlocked,
      'unlockedAt': unlockedAt != null ? Timestamp.fromDate(unlockedAt!) : null,
      'category': category,
      'progress': progress,
      'target': target,
    };
  }

  factory Achievement.fromMap(Map<String, dynamic> map) {
    return Achievement(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      icon: map['icon'] ?? '',
      pointsReward: map['pointsReward'] ?? 0,
      isUnlocked: map['isUnlocked'] ?? false,
      unlockedAt: map['unlockedAt'] is Timestamp 
          ? (map['unlockedAt'] as Timestamp).toDate()
          : null,
      category: map['category'] ?? '',
      progress: map['progress'] ?? 0,
      target: map['target'] ?? 1,
    );
  }
} 