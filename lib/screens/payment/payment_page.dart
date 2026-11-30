
import 'package:material_ui/material_ui.dart';
import 'package:shoogeek/models/cart_item.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shoogeek/data/local_database.dart';
import 'package:shoogeek/data/auth_database.dart';

class PaymentPage extends StatefulWidget {
  final List<CartItem> cartItems;

  const PaymentPage({
    super.key,
    required this.cartItems,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final Color primaryColor = const Color(0xFFFF7043);

  String selectedPayment = 'Cash on Delivery';
  bool isPlacingOrder = false;
  bool isLoadingProfile = true;

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController phoneController =
      TextEditingController();

  final TextEditingController addressController =
      TextEditingController();

  final List<Map<String, dynamic>> paymentMethods = [
    {
      'name': 'Cash on Delivery',
      'subtitle': 'Pay when your order arrives',
      'icon': Icons.money,
    },
    {
      'name': 'GCash',
      'subtitle': 'Pay using your GCash account',
      'icon': Icons.account_balance_wallet_outlined,
    },
    {
      'name': 'Credit / Debit Card',
      'subtitle': 'Visa, Mastercard and other cards',
      'icon': Icons.credit_card,
    },
  ];

  double get subtotal {
    return widget.cartItems.fold(
      0,
      (sum, item) =>
          sum +
          (item.shoe.discountPrice ?? item.shoe.price) *
              item.quantity,
    );
  }

  @override
  void initState() {
    super.initState();
    loadCustomerProfile();
  }

  double get shippingFee {
    return widget.cartItems.isEmpty ? 0 : 150;
  }

  double get total => subtotal + shippingFee;

  String formatPrice(double price) {
    return '₱${price.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+\.)'),
      (match) => '${match[1]},',
    )}';
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Widget sectionTitle(String title, {Widget? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        ?trailing,
      ],
    );
  }

  Future<void> loadCustomerProfile() async {
    try {
      final profile = await DatabaseController.getProfile();

      if (!mounted) return;

      if (profile != null) {
        setState(() {
          nameController.text =
              profile['full_name']?.toString() ?? '';

          phoneController.text =
              profile['phone']?.toString() ?? '';
        });
      }
    } catch (e) {
      debugPrint('Failed to load customer profile: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingProfile = false;
        });
      }
    }
  }

  Widget buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        filled: true,
        fillColor: const Color(0xFFFAFAFA),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryColor),
        ),
      ),
    );
  }

  Widget buildAddressSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          sectionTitle(
            'Delivery Address',
            trailing: Icon(
              Icons.location_on_outlined,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 16),

          buildTextField(
            controller: nameController,
            label: 'Full Name',
            icon: Icons.person_outline,
          ),

          const SizedBox(height: 12),

          buildTextField(
            controller: phoneController,
            label: 'Phone Number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),

          const SizedBox(height: 12),

          buildTextField(
            controller: addressController,
            label: 'Complete Address',
            icon: Icons.home_outlined,
            maxLines: 2,
          ),
        ],
      ),
    );
  }
  
  // ORDER ITEMS
  Widget buildOrderItems() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Order Items (${widget.cartItems.length})'),
          const SizedBox(height: 16),

          ...widget.cartItems.map((item) {
            final shoe = item.shoe;
            final price = shoe.discountPrice ?? shoe.price;

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      shoe.image,
                      width: 75,
                      height: 75,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 75,
                          height: 75,
                          color: Colors.grey.shade100,
                          child: const Icon(Icons.image_outlined),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          shoe.brand.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          shoe.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Size: ${item.selectedSize} • Qty: ${item.quantity}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Text(
                    formatPrice(
                      (price * item.quantity).toDouble(),
                    ),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // PAYMENT METHODS
  Widget buildPaymentMethods() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Payment Method'),
          const SizedBox(height: 12),

          ...paymentMethods.map((method) {
            final isSelected =
                selectedPayment == method['name'];

            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedPayment = method['name'];
                });
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: isSelected
                      ? primaryColor.withValues(alpha: 0.07)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? primaryColor
                        : Colors.grey.shade200,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      method['icon'] as IconData,
                      color: isSelected
                          ? primaryColor
                          : Colors.grey,
                      size: 25,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            method['name'],
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            method['subtitle'],
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: isSelected
                          ? primaryColor
                          : Colors.grey,
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // ORDER SUMMARY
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
              color: isTotal
                  ? Colors.black
                  : Colors.grey.shade600,
              fontSize: isTotal ? 15 : 14,
              fontWeight: isTotal
                  ? FontWeight.bold
                  : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isTotal ? primaryColor : Colors.black,
              fontSize: isTotal ? 19 : 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Order Summary'),
          const SizedBox(height: 12),

          summaryRow('Subtotal', formatPrice(subtotal)),

          summaryRow(
            'Shipping Fee',
            formatPrice(shippingFee),
          ),

          const Divider(height: 20),

          summaryRow(
            'Total Amount',
            formatPrice(total),
            isTotal: true,
          ),
        ],
      ),
    );
  }
  
  // PLACE ORDER
  
Future<void> placeOrder() async {
    if (isPlacingOrder || widget.cartItems.isEmpty) return;

    if (nameController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete your delivery details.'),
        ),
      );
      return;
    }

    setState(() => isPlacingOrder = true);

    try {
      final supabase = Supabase.instance.client;

      final items = widget.cartItems.map((item) {
        return {
          'product_id': item.shoe.id,
          'product_name': item.shoe.name,
          'product_image': item.shoe.image,
          'quantity': item.quantity,
          'selected_size': item.selectedSize,
          'selected_color': item.selectedColor,
        };
      }).toList();

      debugPrint('========== PLACING ORDER ==========');
      debugPrint('Customer: ${nameController.text}');
      debugPrint('Items: ${items.length}');
      debugPrint('Payment: $selectedPayment');

      final orderId = await supabase.rpc(
        'place_customer_order',
        params: {
          'p_full_name': nameController.text.trim(),
          'p_phone': phoneController.text.trim(),
          'p_address': addressController.text.trim(),
          'p_payment_method': selectedPayment,
          'p_items': items,
        },
      );

      debugPrint('ORDER SUCCESS! ID: $orderId');

      // Clear local cart only after successful checkout.
      await CustomerDb.instance.clearCart();

      if (!mounted) return;

      setState(() => isPlacingOrder = false);

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 75,
                ),
                const SizedBox(height: 15),
                const Text(
                  'Order Placed!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Thank you for shopping with ShooGeek!',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text('Order ID: $orderId'),
                const SizedBox(height: 12),
                Text(
                  'Total: ${formatPrice(total)}',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      Navigator.of(context).pop(true);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Continue Shopping'),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } catch (e, stackTrace) {
      debugPrint('========== ORDER ERROR ==========');
      debugPrint('ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      setState(() => isPlacingOrder = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to place order: $e'),
          duration: const Duration(seconds: 6),
        ),
      );
    }
  }


  // BUILD PAYMENT PAGE
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Checkout',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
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

      body: widget.cartItems.isEmpty
          ? const Center(
              child: Text('No items to checkout.'),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  buildAddressSection(),

                  const SizedBox(height: 18),

                  buildOrderItems(),

                  const SizedBox(height: 18),

                  buildPaymentMethods(),

                  const SizedBox(height: 18),

                  buildOrderSummary(),

                  const SizedBox(height: 25),
                ],
              ),
            ),

      bottomNavigationBar: widget.cartItems.isEmpty
          ? null
          : Container(
              padding: const EdgeInsets.fromLTRB(
                20, 15, 20, 20,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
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
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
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
                          onPressed: isPlacingOrder ? null : placeOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(13),
                            ),
                          ),
                          child: isPlacingOrder ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            'Place Order',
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
    );
  }
}
