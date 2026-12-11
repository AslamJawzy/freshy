/// One customer order. Saved in Firebase at /orders/{userId}/{orderId}
class JuiceOrder {
  /// Firebase key. Orders made offline get a temporary id "local_..."
  final String id;
  final String juiceId;
  final String juiceName;
  final String emoji;
  final double unitPrice;
  final String size; // Small, Medium, Large
  final String sugar; // No sugar, Less, Normal
  final bool withIce;
  final int quantity;
  final String note;
  final String status; // Pending, Preparing, Ready, Collected
  final String createdAt; // ISO date text

  const JuiceOrder({
    required this.id,
    required this.juiceId,
    required this.juiceName,
    required this.emoji,
    required this.unitPrice,
    required this.size,
    required this.sugar,
    required this.withIce,
    required this.quantity,
    required this.note,
    required this.status,
    required this.createdAt,
  });


  static const Map<String, double> sizePrice = {
    'Small': 1.0,
    'Medium': 1.3,
    'Large': 1.6,
  };

  static const List<String> sugarLevels = ['No sugar', 'Less', 'Normal'];

  /// FRESHY only takes cash, paid when the customer collects the juice.
  static const String payment = 'Cash on pickup';

  /// Total = price x size x quantity (rounded to whole rupees).
  double get total =>
      (unitPrice * (sizePrice[size] ?? 1.0) * quantity).roundToDouble();

  /// Shows how the total is made, e.g. "Rs. 500 x 1.6 (Large) x 2"
  String get priceBreakdown =>
      'Rs. ${unitPrice.toStringAsFixed(0)} x ${sizePrice[size] ?? 1.0} ($size)'
      ' x $quantity';

  /// true when this order was made offline and is not in Firebase yet.
  bool get isPendingSync => id.startsWith('local_');

  /// Only new orders can be edited or cancelled.
  bool get canChange => status == 'Pending';

  factory JuiceOrder.fromJson(String id, Map<String, dynamic> json) =>
      JuiceOrder(
        id: id,
        juiceId: json['juiceId'] ?? '',
        juiceName: json['juiceName'] ?? '',
        emoji: json['emoji'] ?? '🥤',
        unitPrice: (json['unitPrice'] ?? 0).toDouble(),
        size: json['size'] ?? 'Small',
        sugar: json['sugar'] ?? 'Normal',
        withIce: json['withIce'] ?? false,
        quantity: json['quantity'] ?? 1,
        note: json['note'] ?? '',
        status: json['status'] ?? 'Pending',
        createdAt: json['createdAt'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'juiceId': juiceId,
        'juiceName': juiceName,
        'emoji': emoji,
        'unitPrice': unitPrice,
        'size': size,
        'sugar': sugar,
        'withIce': withIce,
        'quantity': quantity,
        'note': note,
        'status': status,
        'createdAt': createdAt,
        'total': total,
        'payment': payment,
      };

  /// Makes a copy with some values changed (used when editing).
  JuiceOrder copyWith({
    String? id,
    String? size,
    String? sugar,
    bool? withIce,
    int? quantity,
    String? note,
    String? status,
  }) =>
      JuiceOrder(
        id: id ?? this.id,
        juiceId: juiceId,
        juiceName: juiceName,
        emoji: emoji,
        unitPrice: unitPrice,
        size: size ?? this.size,
        sugar: sugar ?? this.sugar,
        withIce: withIce ?? this.withIce,
        quantity: quantity ?? this.quantity,
        note: note ?? this.note,
        status: status ?? this.status,
        createdAt: createdAt,
      );
}
