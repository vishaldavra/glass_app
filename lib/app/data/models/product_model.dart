class Product {
  String? id;
  String name;
  String category; // Aluminium, Glass, Accessories
  String unit; // Nos, Sq.ft, Rft, kg
  double quantity;
  double rate;

  Product({
    this.id,
    required this.name,
    required this.category,
    required this.unit,
    this.quantity = 0.0,
    this.rate = 0.0,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'unit': unit,
      'quantity': quantity,
      'rate': rate,
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'] ?? '',
      category: json['category'] ?? '',
      unit: json['unit'] ?? '',
      quantity: (json['quantity'] ?? 0.0).toDouble(),
      rate: (json['rate'] ?? 0.0).toDouble(),
    );
  }
}
