class Goal {
  final String id;
  final String name;
  final double targetAmount;
  final double currentAmount;
  final DateTime targetDate;

  Goal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.targetDate,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'targetAmount': targetAmount,
    'currentAmount': currentAmount,
    'targetDate': targetDate.toIso8601String(),
  };

  factory Goal.fromMap(Map<String, dynamic> map) => Goal(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    targetAmount: (map['targetAmount'] ?? 0.0).toDouble(),
    currentAmount: (map['currentAmount'] ?? 0.0).toDouble(),
    targetDate: DateTime.parse(map['targetDate']),
  );
}