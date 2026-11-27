
class Shoe {
  final int id;
  final String name;
  final String brand;
  final String category;
  final String description;
  final double price;
  final double? discountPrice;
  final String image;
  final double rating;
  final int reviewCount;
  final int stock;
  final List<int> availableSizes;
  final List<String> colors;
  final bool isFeatured;
  final bool isNewArrival;

  const Shoe({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.image,
    required this.rating,
    required this.reviewCount,
    required this.stock,
    required this.availableSizes,
    required this.colors,
    this.isFeatured = false,
    this.isNewArrival = false,
  });

  double get finalPrice => discountPrice ?? price;

  bool get hasDiscount => discountPrice != null;
}
