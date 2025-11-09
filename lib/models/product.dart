class Product {
  String? id; 
  String name; 
  int quantity; 
  double price; 

  Product({
    this.id,
    required this.name,
    required this.quantity,
    required this.price,
  });

  // Convert Firestore map → Product object
  factory Product.fromMap(Map<String, dynamic> map, [String? id]) {
    return Product(
      id: id,
      name: map['name'] ?? '',
      quantity: map['quantity'] ?? 0,
      price: (map['price'] is int)
          ? (map['price'] as int).toDouble()
          : (map['price'] ?? 0.0),
    );
  }

  // Convert Product object → Firestore map
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
    };
  }
}