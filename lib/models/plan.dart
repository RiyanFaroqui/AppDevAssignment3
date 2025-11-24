/// model representing a meal plan
class Plan {
  final int? id;           ///database id
  final String name;       ///name of plan
  final String date;       ///date of plan
  final double target;     ///target cost per day
  final double total;      ///total cost of  items in the plan

  Plan({this.id, required this.name, required this.date, required this.target, required this.total});

  factory Plan.fromMap(Map<String, dynamic> m) => Plan(
    id: m['id'] as int?,
    name: m['name'] as String,
    date: m['date'] as String,
    target: (m['target'] as num).toDouble(),
    total: (m['total'] as num).toDouble(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'date': date,
    'target': target,
    'total': total,
  };
}
