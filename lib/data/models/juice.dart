/// One juice in the menu. Data comes from Firebase: /menu/{id}
class Juice {
  final String id;
  final String name;
  final String emoji;
  final String category;
  final double price;
  final String description;
  final bool available;

  const Juice({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.price,
    required this.description,
    required this.available,
  });

  /// JSON (Map) -> Dart object. Firebase gives the id as the map key.
  factory Juice.fromJson(String id, Map<String, dynamic> json) => Juice(
        id: id,
        name: json['name'] ?? '',
        emoji: json['emoji'] ?? '🥤',
        category: json['category'] ?? 'Other',
        price: (json['price'] ?? 0).toDouble(),
        description: json['description'] ?? '',
        available: json['available'] ?? true,
      );

  /// Dart object -> JSON (Map). Used to save the menu offline.
  Map<String, dynamic> toJson() => {
        'name': name,
        'emoji': emoji,
        'category': category,
        'price': price,
        'description': description,
        'available': available,
      };
}
