
import 'package:material_ui/material_ui.dart';
import 'package:shoogeek/data/shoe_data.dart';
import 'package:shoogeek/data/auth_database.dart';
import 'package:shoogeek/screens/auth/login_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() =>
      _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final Color primaryColor = const Color(0xFFFF7043);

  int selectedIndex = 0;

  final List<Map<String, dynamic>> recentOrders = [
    {
      'id': '#ORD-001',
      'customer': 'Juan Dela Cruz',
      'product': 'Air Max Pulse',
      'price': 5499.0,
      'status': 'Processing',
    },
    {
      'id': '#ORD-002',
      'customer': 'Maria Santos',
      'product': 'Air Jordan 1 Retro',
      'price': 7999.0,
      'status': 'Delivered',
    },
    {
      'id': '#ORD-003',
      'customer': 'Pedro Reyes',
      'product': 'Ultraboost 22',
      'price': 6200.0,
      'status': 'Pending',
    },
    {
      'id': '#ORD-004',
      'customer': 'Ana Garcia',
      'product': 'Classic Leather',
      'price': 3999.0,
      'status': 'Shipped',
    },
  ];

  String formatPrice(double price) {
    return '₱${price.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+\.)'),
      (match) => '${match[1]},',
    )}';
  }

  Widget buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(15),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 22,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            subtitle,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            const Text(
              'ShooGeek Admin',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Store Management Dashboard',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
              ),
            ),
            
          ],
        ),

        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
          ),
          child: Row( children: [IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.notifications_none,
              color: Colors.black,
            ),
          ),
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(
              Icons.logout,
              color: Colors.deepOrange,
            ),
            tooltip: 'Logout',
            ),
          ]
          ),
        ),
      ],
    );
  }

  Widget buildWelcomeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFF7043),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WELCOME BACK',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),

          SizedBox(height: 10),

          Text(
            'Admin Dashboard 👋',
            style: TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          SizedBox(height: 6),

          Text(
            'Here is what is happening with your store today.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatistics() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: [
        buildStatCard(
          title: 'Total Sales',
          value: '₱85,450',
          icon: Icons.payments_outlined,
          color: primaryColor,
          subtitle: '+12% this week',
        ),

        buildStatCard(
          title: 'Total Orders',
          value: '128',
          icon: Icons.shopping_bag_outlined,
          color: Colors.blue,
          subtitle: '+8% this week',
        ),

        buildStatCard(
          title: 'Products',
          value: '${ShoeData.shoes.length}',
          icon: Icons.inventory_2_outlined,
          color: Colors.green,
          subtitle: 'Available catalog',
        ),

        buildStatCard(
          title: 'Customers',
          value: '96',
          icon: Icons.people_outline,
          color: Colors.purple,
          subtitle: '+15 new customers',
        ),
      ],
    );
  }
  
  // SECTION TITLE
  Widget buildSectionTitle(String title) {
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

  // SALES OVERVIEW
  Widget buildSalesOverview() {
    final sales = [
      8500.0,
      12000.0,
      9500.0,
      14500.0,
      11000.0,
      18000.0,
      12000.0,
    ];

    final days = [
      'Mon',
      'Tue',
      'Wed',
      'Thu',
      'Fri',
      'Sat',
      'Sun',
    ];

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Weekly Sales',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '+12%',
                style: TextStyle(
                  color: Colors.green,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          const Text(
            '₱85,450.00',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(
                sales.length,
                (index) {
                  final maxSales = 18000.0;
                  final height =
                      (sales[index] / maxSales) * 110;

                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            height: height,
                            decoration: BoxDecoration(
                              color: index == 5
                                  ? primaryColor
                                  : primaryColor.withValues(
                                      alpha: 0.25,
                                    ),
                              borderRadius:
                                  BorderRadius.circular(6),
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            days[index],
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ORDER STATUS BADGE
  Widget buildStatusBadge(String status) {
    Color color;

    switch (status) {
      case 'Delivered':
        color = Colors.green;
        break;
      case 'Processing':
        color = Colors.blue;
        break;
      case 'Shipped':
        color = Colors.purple;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // RECENT ORDERS
  Widget buildRecentOrders() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          ...recentOrders.take(4).map((order) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 10,
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(
                            alpha: 0.1,
                          ),
                          borderRadius:
                              BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.shopping_bag_outlined,
                          color: primaryColor,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              order['id'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),

                            const SizedBox(height: 4),

                            Text(
                              order['customer'],
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 11,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              order['product'],
                              style: const TextStyle(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.end,
                        children: [
                          Text(
                            formatPrice(
                              order['price'] as double,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),

                          const SizedBox(height: 7),

                          buildStatusBadge(
                            order['status'],
                          ),
                        ],
                      ),
                    ],
                  ),

                  if (order != recentOrders.last)
                    const Divider(height: 20),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // LOW STOCK ALERTS
  Widget buildLowStockAlerts() {
    final lowStockShoes = ShoeData.shoes
        .where((shoe) => shoe.stock <= 20)
        .toList();

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        children: [
          ...lowStockShoes.map((shoe) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 9,
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      shoe.image,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (
                        context,
                        error,
                        stackTrace,
                      ) {
                        return Container(
                          width: 48,
                          height: 48,
                          color: Colors.grey.shade100,
                          child: const Icon(
                            Icons.image_outlined,
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          shoe.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          shoe.brand,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.end,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.redAccent,
                        size: 20,
                      ),

                      Text(
                        '${shoe.stock} pairs left',
                        style: const TextStyle(
                          color: Colors.redAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
  
  // QUICK ACTION BUTTON
  Widget buildQuickAction({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 18,
            horizontal: 8,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.grey.shade200,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                color: primaryColor,
                size: 27,
              ),

              const SizedBox(height: 9),

              Text(
                title,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // QUICK ACTIONS
  Widget buildQuickActions() {
    return Row(
      children: [
        buildQuickAction(
          icon: Icons.inventory_2_outlined,
          title: 'Products',
          onTap: () {
            setState(() {
              selectedIndex = 1;
            });
          },
        ),

        const SizedBox(width: 10),

        buildQuickAction(
          icon: Icons.receipt_long_outlined,
          title: 'Orders',
          onTap: () {
            setState(() {
              selectedIndex = 2;
            });
          },
        ),

        const SizedBox(width: 10),

        buildQuickAction(
          icon: Icons.people_outline,
          title: 'Customers',
          onTap: () {
            setState(() {
              selectedIndex = 3;
            });
          },
        ),
      ],
    );
  }

  // DASHBOARD CONTENT
  Widget buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildHeader(),

          const SizedBox(height: 20),

          buildWelcomeCard(),

          const SizedBox(height: 22),

          buildSectionTitle('Store Overview'),

          buildStatistics(),

          const SizedBox(height: 22),

          buildSectionTitle('Sales Overview'),

          buildSalesOverview(),

          const SizedBox(height: 22),

          buildSectionTitle('Quick Actions'),

          buildQuickActions(),

          const SizedBox(height: 22),

          buildSectionTitle('Recent Orders'),

          buildRecentOrders(),

          const SizedBox(height: 22),

          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Low Stock Alerts',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                'View All',
                style: TextStyle(
                  color: primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          buildLowStockAlerts(),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // BOTTOM NAVIGATION
  Widget buildBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: selectedIndex,
      onTap: (index) {
        setState(() {
          selectedIndex = index;
        });
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: primaryColor,
      unselectedItemColor: Colors.grey,
      selectedFontSize: 11,
      unselectedFontSize: 11,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard_outlined),
          activeIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.inventory_2_outlined),
          label: 'Products',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_outlined),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_outline),
          label: 'Profile',
        ),
      ],
    );
  }

  Future<void> logout(BuildContext context) async {
    try {
      await AuthController.logout();
      if (!context.mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (context) => const LoginPage(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logout failed. Please try again.'),
        ),
      );
      debugPrint('Logout error: $e');
    }
  }

  // MAIN BUILD
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),

      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: [
            buildDashboardContent(),

            const Center(
              child: Text('Product Management'),
            ),

            const Center(
              child: Text('Order Management'),
            ),

            const Center(
              child: Text('Admin Profile'),
            ),
            
          ],
        ),
      ),

      bottomNavigationBar: buildBottomNavigation(),
    );
  }
}


