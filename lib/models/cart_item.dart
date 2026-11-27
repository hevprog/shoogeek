import 'package:shoogeek/data/shoe_model.dart';

class CartItem {
  final Shoe shoe;
  int quantity;
  int selectedSize;
  String selectedColor;

  CartItem({
    required this.shoe,
    this.quantity = 1,
    required this.selectedSize,
    required this.selectedColor,
  });
}