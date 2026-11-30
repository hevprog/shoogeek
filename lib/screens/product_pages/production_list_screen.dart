
import 'package:material_ui/material_ui.dart';

import 'package:shoogeek/data/shoe_data.dart';

import 'package:shoogeek/screens/product_pages/cart_page.dart';
import 'package:shoogeek/screens/product_pages/profile_page.dart';
import 'package:shoogeek/data/auth_database.dart';
import 'package:shoogeek/screens/auth/login_screen.dart';
import 'package:shoogeek/data/shoe_model.dart';

import 'package:shoogeek/screens/product_pages/home_header.dart';
import 'package:shoogeek/screens/product_pages/shoe_product_card.dart';

class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

  static const Color primary = Color(0xFFFF5722);
  static const Color background = Color(0xFFF7F8FA);
  static const Color dark = Color(0xFF191919);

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

  @override
  Widget build(BuildContext context) {
    final shoes = ShoeData.shoes;

    return Scaffold(
      backgroundColor: background,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,

        title: Row(
          children: [
            const Icon(
              Icons.directions_run_rounded,
              color: primary,
              size: 30,
            ),
            const SizedBox(width: 8),
            const Text(
              'Shoogeek',
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w900,
                color: dark,
                letterSpacing: -0.8,
              ),
            ),
          ],
        ),

        actions: [
          IconButton(
            tooltip: 'Shopping Cart',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartPage(),
                ),
              );
            },
            icon: const Icon(
              Icons.shopping_bag_outlined,
              color: dark,
            ),
          ),

          IconButton(
            tooltip: 'My Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
            icon: const Icon(
              Icons.person_outline_rounded,
              color: dark,
            ),
          ),

          PopupMenuButton<String>(
            icon: const Icon(
              Icons.more_vert,
              color: dark,
            ),
            onSelected: (value) {
              if (value == 'logout') {
                logout(context);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: primary),
                    SizedBox(width: 10),
                    Text('Logout'),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(width: 5),
        ],
      ),

      body: CustomScrollView(
        slivers: [
          // PART 2 GOES HERE
          HomeHeader(productCount: shoes.length),
          

          // PART 3 GOES HERE
          
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 25),

              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final Shoe shoe = shoes[index];

                    return ShoeProductCard(
                      shoe: shoe,
                    );
                  },
                  childCount: shoes.length,
                ),

                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.66,
                ),
              ),
            ),

        ],
      ),
    );
  }
}
