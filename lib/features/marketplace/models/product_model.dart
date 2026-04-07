class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String condition;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.condition,
  });

  factory Product.fromMap(Map<String, dynamic> data, String documentId) {
    return Product(
      id: documentId,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      condition: data['condition'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'price': price,
      'condition': condition,
    };
  }
}
