class Product {
  final String docId;
  final int id;
  final String name;
  final String category;
  final String image;
  final String description;
  final double price;
  final double oldPrice;
  final List<String> sizes;
  final List<String> colors;
  final bool isNew;
  final bool isPopular;

  const Product({
    this.docId = '',
    required this.id,
    required this.name,
    required this.category,
    required this.image,
    required this.description,
    required this.price,
    required this.oldPrice,
    required this.sizes,
    required this.colors,
    this.isNew = false,
    this.isPopular = false,
  });

  factory Product.fromFirestore(
      Map<String, dynamic> data, [
        String docId = '',
      ]) {
    return Product(
      docId: docId,
      id: data['id'] ?? 0,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      image: data['image'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0).toDouble(),
      oldPrice: (data['oldPrice'] ?? 0).toDouble(),
      sizes: List<String>.from(data['sizes'] ?? []),
      colors: List<String>.from(data['colors'] ?? []),
      isNew: data['isNew'] ?? false,
      isPopular: data['isPopular'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'image': image,
      'description': description,
      'price': price,
      'oldPrice': oldPrice,
      'sizes': sizes,
      'colors': colors,
      'isNew': isNew,
      'isPopular': isPopular,
    };
  }
}