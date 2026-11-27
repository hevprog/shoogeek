import 'package:shoogeek/data/shoe_model.dart';


class CartItem {
  final Shoe shoe;
  int quantity;
  int selectedSize;

  CartItem({
    required this.shoe,
    this.quantity = 1,
    required this.selectedSize,
  });
}