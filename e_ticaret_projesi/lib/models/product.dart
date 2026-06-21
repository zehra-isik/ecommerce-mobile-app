class Product {
  final int id;
  final String name;
  final int price;
  final String description;
  final String image;

  Product({required this.id, required this.name, required this.price, required this.description, required this.image});

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.parse(json['id'].toString()),
      name: json['name'],
      price: int.parse(json['price'].toString()),
      description: json['description'],
      image: json['image'],
    );
  }
}