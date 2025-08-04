class Category {
  final String id;
  final String name;
  final double budgeted;

  Category({
    required this.id,
    required this.name,
    required this.budgeted,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'budgeted': budgeted,
  };

  factory Category.fromMap(Map<String, dynamic> map) => Category(
    id: map['id'] ?? '',
    name: map['name'] ?? '',
    budgeted: (map['budgeted'] ?? 0.0).toDouble(),
  );
}