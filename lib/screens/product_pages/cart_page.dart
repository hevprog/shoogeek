
import 'package:material_ui/material_ui.dart';
import 'package:shoogeek/models/cart_item.dart';
import 'package:shoogeek/data/shoe_data.dart';
import 'package:shoogeek/screens/payment/payment_page.dart';

import 'package:shoogeek/data/local_database.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  final Color primaryColor = const Color(0xFFFF7043);

  // Mock cart items from ShoeData
  List<CartItem> cartItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    try {
      final items = await CustomerDb.instance.getCart();

      if (!mounted) return;

      setState(() {
        cartItems = items;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading cart: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  double get subtotal {
    return cartItems.fold(
      0,
      (sum, item) =>
          sum + (item.shoe.discountPrice ?? item.shoe.price) *
              item.quantity,
    );
  }

  double get shippingFee {
    return cartItems.isEmpty ? 0 : 150;
  }

  double get total => subtotal + shippingFee;

  String formatPrice(double price) {
    return '₱${price.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+\.)'),
      (match) => '${match[1]},',
    )}';
  }

  Future<void> increaseQuantity(int index) async {
    final item = cartItems[index];

    if (item.quantity >= item.shoe.stock) return;

    final newQuantity = item.quantity + 1;

    try {
      await CustomerDb.instance.updateQuantity(
        shoeId: item.shoe.id,
        selectedSize: item.selectedSize,
        selectedColor: item.selectedColor,
        quantity: newQuantity,
      );

      if (!mounted) return;

      setState(() {
        item.quantity = newQuantity;
      });
    } catch (e) {
      debugPrint('Error increasing quantity: $e');
    }
  }

  Future<void> decreaseQuantity(int index) async {
    final item = cartItems[index];

    if (item.quantity <= 1) return;

    final newQuantity = item.quantity - 1;

    try {
      await CustomerDb.instance.updateQuantity(
        shoeId: item.shoe.id,
        selectedSize: item.selectedSize,
        selectedColor: item.selectedColor,
        quantity: newQuantity,
      );

      if (!mounted) return;

      setState(() {
        item.quantity = newQuantity;
      });
    } catch (e) {
      debugPrint('Error decreasing quantity: $e');
    }
  }

  Future<void> removeItem(int index) async {
  final item = cartItems[index];

  try {
    await CustomerDb.instance.removeFromCart(
      shoeId: item.shoe.id,
      selectedSize: item.selectedSize,
      selectedColor: item.selectedColor
    );

    if (!mounted) return;

    setState(() {
      cartItems.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Item removed from cart'),
      ),
    );
  } catch (e) {
    debugPrint('Error removing item: $e');
  }
}

  Widget buildCartItem(int index) {
    final item = cartItems[index];
    final shoe = item.shoe;
    final price = shoe.discountPrice ?? shoe.price;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              shoe.image,
              width: 105,
              height: 115,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 105,
                  height: 115,
                  color: Colors.grey.shade100,
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    color: Colors.grey,
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 13),

          // Product details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        shoe.brand,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => removeItem(index),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.redAccent,
                        size: 21,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                Text(
                  shoe.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  'Size: ${item.selectedSize}',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
                Text(
                  'Color: ${item.selectedColor}',
                ),

                const SizedBox(height: 8),

                Row(
                  children: [
                    Text(
                      formatPrice(price.toDouble()),
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const Spacer(),

                    // Quantity controls
                    Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7F7F7),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          quantityButton(
                            icon: Icons.remove,
                            onTap: () =>
                                decreaseQuantity(index),
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                            ),
                            child: Text(
                              '${item.quantity}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          quantityButton(
                            icon: Icons.add,
                            onTap: () =>
                                increaseQuantity(index),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget quantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(
          icon,
          size: 17,
          color: primaryColor,
        ),
      ),
    );
  }

  Widget summaryRow(
    String title,
    String value, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight:
                  isTotal ? FontWeight.bold : FontWeight.normal,
              color: isTotal ? Colors.black : Colors.grey.shade600,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: FontWeight.bold,
              color: isTotal ? primaryColor : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget emptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 90,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 20),
            const Text(
              'Your Cart is Empty',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Looks like you haven\'t added any shoes yet.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Continue Shopping'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'My Cart',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
            size: 20,
          ),
        ),
      ),

      body: isLoading
            ? const Center(
                child: CircularProgressIndicator(),
              )
            : cartItems.isEmpty
                ? emptyCart()
                : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Shopping Items (${cartItems.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 15),

                        ...List.generate(
                          cartItems.length,
                          (index) => buildCartItem(index),
                        ),

                        const SizedBox(height: 12),

                        // Order Summary
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.grey.shade200,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Order Summary',
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 12),

                              summaryRow(
                                'Subtotal',
                                formatPrice(subtotal),
                              ),

                              summaryRow(
                                'Shipping Fee',
                                formatPrice(shippingFee),
                              ),

                              const Divider(height: 20),

                              summaryRow(
                                'Total',
                                formatPrice(total),
                                isTotal: true,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Checkout section
                Container(
                  padding: const EdgeInsets.fromLTRB(
                    20, 15, 20, 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 10,
                        offset: const Offset(0, -3),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text(
                                'Total Amount',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                formatPrice(total),
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 19,
                                ),
                              ),
                            ],
                          ),
                        ),

                        Expanded(
                          child: SizedBox(
                            height: 52,
                            child: ElevatedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Proceeding to checkout!',
                                    ),
                                    
                                  ),
                                );
                                Navigator.push(context, MaterialPageRoute(builder: (context) => PaymentPage(cartItems: cartItems)));
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(13),
                                ),
                              ),
                              child: const Text(
                                'Checkout',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
