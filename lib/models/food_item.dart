///model representing a food item
class FoodItem {
  final int? id;         ///database id
  final String name;     ///name of the food
  final double price;    ///cost of food

  FoodItem({this.id, required this.name, required this.price});

  factory FoodItem.fromMap(Map<String, dynamic> m) => FoodItem(
    id: m['id'] as int?,
    name: m['name'] as String,
    price: (m['price'] as num).toDouble(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'price': price,
  };
}
