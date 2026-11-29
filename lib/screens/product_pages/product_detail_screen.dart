
import 'package:material_ui/material_ui.dart';
import 'package:shoogeek/data/shoe_model.dart';

import 'package:shoogeek/data/local_database.dart';
import 'package:shoogeek/data/product_database.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Shoe shoe;

  const ProductDetailsScreen({
    super.key,
    required this.shoe,
  });

  @override
  State<ProductDetailsScreen> createState() =>
      _ProductDetailsScreenState();
}

class _ProductDetailsScreenState
    extends State<ProductDetailsScreen> {
  int? selectedSize;
  String? selectedColor;
  int quantity = 1;

  late Shoe currentShoe;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    currentShoe = widget.shoe;
    loadLatestProduct();
  }
  Future<void> loadLatestProduct() async {
  try {
    debugPrint('Loading latest product: ${widget.shoe.id}');

    final products = await ProductDatabase.getProducts();

    final updatedShoe = products.firstWhere(
      (shoe) => shoe.id == widget.shoe.id,
    );

    if (!mounted) return;

    setState(() {
      currentShoe = updatedShoe;
      isLoading = false;
    });

    debugPrint('Updated stock: ${currentShoe.stock}');
    debugPrint('Updated price: ${currentShoe.price}');
  } catch (e) {
    debugPrint('PRODUCT REFRESH ERROR: $e');

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }
}

  Future<void> addToCart() async {
    if (selectedSize == null || selectedColor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please select a size and color first.",
          ),
        ),
      );
      return;
    }

    try {
      await CustomerDb.instance.addToCart(
        shoeId: widget.shoe.id,
        selectedSize: selectedSize!,
        selectedColor: selectedColor!,
        quantity: quantity,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${widget.shoe.name} added to cart!",
          ),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint("ADD TO CART ERROR: $e");
      debugPrint("STACK TRACE: $stackTrace");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Database error: $e"),
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final shoe = currentShoe;

    final discount = shoe.hasDiscount
        ? ((shoe.price - shoe.finalPrice) / shoe.price * 100)
            .round()
        : 0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App bar
            SliverAppBar(
              backgroundColor: Colors.white,
              elevation: 0,
              pinned: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.favorite_border),
                  onPressed: () {},
                ),
                const SizedBox(width: 8),
              ],
            ),

            // Product image
            SliverToBoxAdapter(
              child: Container(
                height: 300,
                color: const Color(0xFFF5F5F5),
                width: double.infinity,
                child: Image.network(
                  shoe.image,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(
                      Icons.image_not_supported_outlined,
                      size: 60,
                      color: Colors.grey,
                    );
                  },
                  loadingBuilder: (context, child, progress) {
                    if (progress == null) return child;

                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  },
                ),
              ),
            ),

            // Product information
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Brand and category
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "${shoe.brand.toUpperCase()} • ${shoe.category.toUpperCase()}",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                        if (shoe.isNewArrival)
                          const Text(
                            "NEW ARRIVAL",
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Product name
                    Text(
                      shoe.name,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Rating
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 20,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          shoe.rating.toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          "(${shoe.reviewCount} reviews)",
                          style: const TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Price
                    Row(
                      children: [
                        Text(
                          "₱${shoe.finalPrice.toStringAsFixed(2)}",
                          style: const TextStyle(
                            fontSize: 25,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 10),

                        if (shoe.hasDiscount) ...[
                          Text(
                            "₱${shoe.price.toStringAsFixed(2)}",
                            style: const TextStyle(
                              color: Colors.grey,
                              decoration:
                                  TextDecoration.lineThrough,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              "$discount% OFF",
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 25),
                    const Divider(),
                    const SizedBox(height: 15),

                    // Description
                    const Text(
                      "Description",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      shoe.description,
                      style: const TextStyle(
                        color: Colors.grey,
                        height: 1.6,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // Available sizes
                    const Text(
                      "Select Size",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: shoe.availableSizes.map((size) {
                        final isSelected = selectedSize == size;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedSize = size;
                            });
                          },
                          child: Container(
                            width: 48,
                            height: 45,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? Colors.black
                                  : Colors.white,
                              borderRadius:
                                  BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.black
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Text(
                              size.toString(),
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 25),

                    // Available colors
                    const Text(
                      "Select Color",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Wrap(
                      spacing: 12,
                      children: shoe.colors.map((color) {
                        final isSelected = selectedColor == color;

                        return ChoiceChip(
                          label: Text(color),
                          selected: isSelected,
                          selectedColor: Colors.black,
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : Colors.black,
                          ),
                          onSelected: (selected) {
                            setState(() {
                              selectedColor =
                                  selected ? color : null;
                            });
                          },
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 25),

                    // Stock
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Availability",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          shoe.stock > 0
                              ? "${shoe.stock} pairs available"
                              : "Out of stock",
                          style: TextStyle(
                            color: shoe.stock > 0
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Quantity selector
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          "Quantity",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            IconButton(
                              onPressed: quantity > 1
                                  ? () {
                                      setState(() {
                                        quantity--;
                                      });
                                    }
                                  : null,
                              icon: const Icon(
                                Icons.remove_circle_outline,
                              ),
                            ),
                            Text(
                              "$quantity",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            IconButton(
                              onPressed: quantity < shoe.stock
                                  ? () {
                                      setState(() {
                                        quantity++;
                                      });
                                    }
                                  : null,
                              icon: const Icon(
                                Icons.add_circle_outline,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // Bottom add to cart button
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: shoe.stock <= 0
                  ? null
                  : addToCart,
              child: Text(
                shoe.stock > 0 ? "ADD TO CART" : "OUT OF STOCK",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
