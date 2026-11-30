


import 'package:material_ui/material_ui.dart';
import 'package:shoogeek/data/auth_database.dart';
import 'package:shoogeek/data/order_database.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color primaryColor = const Color(0xFFFF7043);

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController phoneController =
      TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  List<Map<String, dynamic>> myOrders = [];
  bool isLoadingOrders = true;
  String? ordersError;

  @override
  void initState() {
    super.initState();

    loadProfile();
    loadMyOrders();
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    super.dispose();
  }
  // LOAD CUSTOMER ORDERS
  Future<void> loadMyOrders() async {
    try {
      debugPrint('========== LOADING CUSTOMER ORDERS ==========');

      final orders = await OrderDatabase.getMyOrders();

      if (!mounted) return;

      setState(() {
        myOrders = orders;
        ordersError = null;
      });

      debugPrint('Customer orders loaded successfully.');

    } catch (e) {
      debugPrint('FAILED TO LOAD CUSTOMER ORDERS: $e');

      if (!mounted) return;

      setState(() {
        ordersError = e.toString();
      });

    } finally {
      if (mounted) {
        setState(() {
          isLoadingOrders = false;
        });
      }
    }
  }

  // LOAD CUSTOMER PROFILE
  Future<void> loadProfile() async {
    try {
      final profile = await DatabaseController.getProfile();

      if (!mounted) return;

      if (profile == null) {
        throw Exception('Customer profile not found.');
      }

      nameController.text =
          profile['full_name']?.toString() ?? '';

      phoneController.text =
          profile['phone']?.toString() ?? '';

    } catch (e) {
      if (!mounted) return;

      showMessage('Failed to load profile: $e');

    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // SAVE PROFILE CHANGES
 
Future<void> saveProfile() async {
  if (isSaving) return;

  final fullName = nameController.text.trim();
  final phone = phoneController.text.trim();

  debugPrint('========== PROFILE UPDATE START ==========');

  debugPrint('Current User ID: ${DatabaseController.supabase.auth.currentUser?.id}');
  debugPrint('New Full Name: $fullName');
  debugPrint('New Phone Number: $phone');

  if (fullName.isEmpty || phone.isEmpty) {
    debugPrint('UPDATE CANCELLED: Empty profile fields.');
    showMessage('Please complete all fields.');
    return;
  }

  setState(() {
    isSaving = true;
  });

  try {
    debugPrint('Sending update request to Supabase...');

    await DatabaseController.updateProfile(
      fullName: fullName,
      phone: phone,
    );

    debugPrint('SUPABASE UPDATE SUCCESS!');

    // Retrieve updated profile to verify changes.
    final updatedProfile =
        await DatabaseController.getProfile();

    debugPrint('========== UPDATED PROFILE ==========');
    debugPrint('Full Name: ${updatedProfile?['full_name']}');
    debugPrint('Phone: ${updatedProfile?['phone']}');
    debugPrint('=====================================');

    if (!mounted) return;

    showMessage('Profile updated successfully!');

  } catch (e, stackTrace) {
    debugPrint('========== PROFILE UPDATE FAILED ==========');
    debugPrint('ERROR: $e');
    debugPrint('STACK TRACE: $stackTrace');
    debugPrint('============================================');

    if (!mounted) return;

    showMessage('Failed to update profile: $e');

  } finally {
    if (mounted) {
      setState(() {
        isSaving = false;
      });
    }

    debugPrint('========== PROFILE UPDATE END ==========');
  }
}

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.grey;

      case 'confirmed':
        return Colors.deepOrange;

      case 'processing':
        return Colors.orange;

      case 'shipped':
        return Colors.blue;

      case 'delivered':
        return Colors.green;

      case 'cancelled':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }
  


  // MESSAGE
  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }


  // PROFILE TEXT FIELD
  Widget buildProfileField({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 9),

        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(
              icon,
              color: primaryColor,
            ),
            filled: true,
            fillColor: const Color(0xFFFAFAFA),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.grey.shade200,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Colors.grey.shade200,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: primaryColor,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildOrderCard(Map<String, dynamic> order) {
    final status = order['status']?.toString() ?? 'pending';

    final orderId = order['id'];

    final total =
        double.tryParse(order['total_amount'].toString()) ?? 0;

    final paymentMethod =
        order['payment_method']?.toString() ?? 'Unknown';

    final date = DateTime.tryParse(
      order['created_at']?.toString() ?? '',
    );

    final formattedDate = date != null
        ? date.toLocal().toString().split(' ')[0]
        : 'Unknown date';

    final statusColor = getStatusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ORDER ID AND STATUS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              Text(
                'Order #$orderId',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 15,
                color: Colors.grey,
              ),
              const SizedBox(width: 7),
              Text(
                formattedDate,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                size: 15,
                color: Colors.grey,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  paymentMethod,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const Divider(height: 22),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              const Text(
                'Total Amount',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),

              Text(
                '₱${total.toStringAsFixed(2)}',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  Widget buildMyOrdersSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // SECTION HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [

              const Text(
                'My Orders',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              IconButton(
                onPressed: isLoadingOrders
                    ? null
                    : () {
                        setState(() {
                          isLoadingOrders = true;
                        });

                        loadMyOrders();
                      },
                icon: Icon(
                  Icons.refresh,
                  color: primaryColor,
                ),
                tooltip: 'Refresh Orders',
              ),
            ],
          ),

          const SizedBox(height: 10),

          // LOADING
          if (isLoadingOrders)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: CircularProgressIndicator(
                  color: primaryColor,
                ),
              ),
            )

          // ERROR
          else if (ordersError != null)
            Center(
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 35,
                  ),
                  const SizedBox(height: 8),
                  const Text('Unable to load orders.'),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        isLoadingOrders = true;
                      });

                      loadMyOrders();
                    },
                    child: const Text('Try Again'),
                  ),
                ],
              ),
            )

          // NO ORDERS
          else if (myOrders.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.shopping_bag_outlined,
                      size: 50,
                      color: Colors.grey.shade400,
                    ),

                    const SizedBox(height: 10),

                    const Text(
                      'No orders yet',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Your purchases will appear here.',
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )

          // DISPLAY ORDERS
          else
            ...myOrders.map(
              (order) => buildOrderCard(order),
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
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'My Profile',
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

      body: isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: primaryColor,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // PROFILE HEADER
                  Center(
                    child: Column(
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            color: primaryColor.withValues(
                              alpha: 0.12,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.person,
                            size: 55,
                            color: primaryColor,
                          ),
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'Personal Information',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        const Text(
                          'Manage your account details',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 35),

                  // PROFILE FORM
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
                          'Account Details',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 22),

                        buildProfileField(
                          label: 'Full Name',
                          hint: 'Enter your full name',
                          icon: Icons.person_outline,
                          controller: nameController,
                        ),

                        const SizedBox(height: 20),

                        buildProfileField(
                          label: 'Phone Number',
                          hint: 'Enter your phone number',
                          icon: Icons.phone_outlined,
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                        ),

                        const SizedBox(height: 28),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : saveProfile,

                            style: ElevatedButton.styleFrom(
                              backgroundColor: primaryColor,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius.circular(12),
                              ),
                            ),

                            child: isSaving
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Text(
                                    'Save Changes',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  buildMyOrdersSection(),
                ],
              ),
            ),
    );
  }
}
