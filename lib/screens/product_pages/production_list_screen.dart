import 'package:material_ui/material_ui.dart';

import 'package:shoogeek/data/shoe_data.dart';
import 'package:shoogeek/data/shoe_model.dart';
import 'package:shoogeek/screens/product_pages/product_detail_screen.dart';
import 'package:shoogeek/screens/product_pages/cart_page.dart';
import 'package:shoogeek/screens/product_pages/profile_page.dart';

import 'package:shoogeek/data/auth_database.dart';
import 'package:shoogeek/screens/auth/login_screen.dart';


class ProductListScreen extends StatelessWidget {
  const ProductListScreen({super.key});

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
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(
            Icons.directions_run_rounded,
            color: Colors.deepOrange,
            size: 30,
            ),
            const SizedBox(width: 10),
            const Text(
            "Shoogeek",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
              color: Colors.black,
            ),
            ),
            const SizedBox(width: 50, ),
            Text("my cart", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),),
            IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => CartPage())),
            icon: const Icon(Icons.shopping_cart, color: Colors.black,)
            ),
            // PROFILE BUTTON
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProfileScreen(),
                  ),
                );
              },
              icon: const Icon(
                Icons.person_outline,
                color: Colors.deepOrange,
              ),
              tooltip: 'My Profile',
            ),

            // LOGOUT BUTTON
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
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: shoes.length,
        gridDelegate:
            const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 12,
          childAspectRatio: 0.65,
        ),
        itemBuilder: (context, index) {
          final Shoe shoe = shoes[index];

          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      ProductDetailsScreen(shoe: shoe),
                ),
              );
            },
            child: Card(
              elevation: 1,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xFFF5F5F5),
                      child: Image.network(
                        shoe.image,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.image),
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          shoe.brand,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          shoe.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "₱${shoe.finalPrice.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.amber,
                              size: 15,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              shoe.rating.toString(),
                              style: const TextStyle(
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}