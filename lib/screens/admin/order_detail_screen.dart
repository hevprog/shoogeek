
import 'package:material_ui/material_ui.dart';
import 'package:shoogeek/data/order_database.dart';

class OrderDetailsScreen extends StatefulWidget {
  final Map<String, dynamic> order;

  const OrderDetailsScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailsScreen> createState() =>
      _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  final Color primaryColor = const Color(0xFFFF7043);

  List<Map<String, dynamic>> items = [];
  bool isLoading = true;
  bool isUpdating = false;

  late String selectedStatus;

  final List<String> statuses = [
    'pending',
    'confirmed',
    'processing',
    'shipped',
    'delivered',
    'cancelled',
  ];

  @override
  void initState() {
    super.initState();

    final dbStatus = (widget.order['status'] ?? 'pending')
        .toString()
        .trim()
        .toLowerCase();

    selectedStatus = statuses.contains(dbStatus)
        ? dbStatus
        : 'pending';

    loadItems();
  }

  Future<void> loadItems() async {
    try {
      final result = await OrderDatabase.getOrderItems(
        widget.order['id'] as int,
      );

      if (!mounted) return;

      setState(() {
        items = result;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('ORDER ITEMS ERROR: $e');

      if (!mounted) return;

      setState(() => isLoading = false);
    }
  }

  String formatPrice(dynamic value) {
    return '₱${(value as num).toStringAsFixed(2)}';
  }

  Future<void> updateStatus() async {
    if (selectedStatus == widget.order['status'].toString().trim().toLowerCase()) {
      return;
    }

    setState(() => isUpdating = true);

    try {
      await OrderDatabase.updateOrderStatus(
        orderId: widget.order['id'] as int,
        status: selectedStatus,
      );

      if (!mounted) return;

      setState(() {
        widget.order['status'] = selectedStatus;
        isUpdating = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order status updated successfully!'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('STATUS UPDATE ERROR: $e');

      if (!mounted) return;

      setState(() => isUpdating = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update status: $e'),
        ),
      );
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildCustomerDetails() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Customer Information'),
          infoRow(
            'Full Name',
            widget.order['full_name'] ?? '',
          ),
          infoRow(
            'Phone',
            widget.order['phone'] ?? '',
          ),
          infoRow(
            'Address',
            widget.order['delivery_address'] ?? '',
          ),
          infoRow(
            'Payment',
            widget.order['payment_method'] ?? '',
          ),
        ],
      ),
    );
  }

  Widget buildOrderItems() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (items.isEmpty) {
      return const Text('No order items found.');
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Purchased Products'),

          ...items.map((item) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item['product_image'] ?? '',
                      width: 65,
                      height: 65,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Container(
                        width: 65,
                        height: 65,
                        color: Colors.grey.shade100,
                        child: const Icon(
                          Icons.image_outlined,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['product_name'] ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Size: ${item['selected_size']}',
                        ),
                        Text(
                          'Color: ${item['selected_color']}',
                        ),
                        Text(
                          'Quantity: ${item['quantity']}',
                        ),
                      ],
                    ),
                  ),

                  Text(
                    formatPrice(item['subtotal']),
                    style: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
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

  Widget buildSummary() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Payment Summary'),

          infoRow(
            'Shipping Fee',
            formatPrice(widget.order['shipping_fee']),
          ),

          const Divider(),

          infoRow(
            'Total Amount',
            formatPrice(widget.order['total_amount']),
          ),
        ],
      ),
    );
  }

  Widget buildStatusSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          sectionTitle('Update Order Status'),

          DropdownButtonFormField<String>(
            initialValue: selectedStatus,
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            items: statuses.map((status) {
              return DropdownMenuItem(
                value: status,
                child: Text(status),
              );
            }).toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedStatus = value);
              }
            },
          ),

          const SizedBox(height: 15),

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: isUpdating ||
                      selectedStatus == widget.order['status'].toString().trim().toLowerCase()
                  ? null
                  : updateStatus,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: isUpdating
                  ? const CircularProgressIndicator(
                      color: Colors.white,
                    )
                  : const Text('Save Status'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),

      appBar: AppBar(
        title: Text(
          'Order #${widget.order['id']}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildCustomerDetails(),

            const SizedBox(height: 18),

            buildOrderItems(),

            const SizedBox(height: 18),

            buildSummary(),

            const SizedBox(height: 18),

            buildStatusSection(),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
