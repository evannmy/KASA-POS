class Product {
  final int? id;
  final String name;
  final int price;
  final int stock;
  final int? categoryId;

  Product({
    this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.categoryId,
  });

  factory Product.fromMap(Map<String, dynamic> json) => Product(
    id: json['id'],
    name: json['name'],
    price: json['price'],
    stock: json['stock'],
    categoryId: json['category_id'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'price': price,
    'stock': stock,
    'category_id': categoryId, // Simpan ke DB
  };
}
