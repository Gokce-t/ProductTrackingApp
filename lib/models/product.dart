class Product {
  int id;
  String name;
  double price;
  int stock;
  String? description;

  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.description,
  });

  Product copyWith({
    int? id,
    String? name,
    double? price,
    int? stock,
    String? description,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      description: description ?? this.description,
    );
  }
}