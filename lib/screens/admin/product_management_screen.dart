
import 'package:material_ui/material_ui.dart';
import 'package:shoogeek/data/product_database.dart';
import 'package:shoogeek/data/shoe_model.dart';

class ProductManagementScreen extends StatefulWidget {
  const ProductManagementScreen({super.key});

  @override
  State<ProductManagementScreen> createState() =>
      _ProductManagementScreenState();
}

class _ProductManagementScreenState
    extends State<ProductManagementScreen> {
  final Color primaryColor = const Color(0xFFFF7043);

  late Future<List<Shoe>> productsFuture;
  String searchQuery = '';

  @override
  void initState() {
    super.initState();
    productsFuture = ProductDatabase.getProducts();
  }

  void refreshProducts() {
    setState(() {
      productsFuture = ProductDatabase.getProducts();
    });
  }

  Future<void> editProduct(Shoe shoe) async {
    final stockController =
        TextEditingController(text: shoe.stock.toString());

    final priceController =
        TextEditingController(text: shoe.price.toStringAsFixed(2));

    final discountController = TextEditingController(
      text: shoe.discountPrice?.toStringAsFixed(2) ?? '',
    );

    final formKey = GlobalKey<FormState>();

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        bool saving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text('Edit ${shoe.name}'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${shoe.brand} • ${shoe.category}',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),

                      TextFormField(
                        controller: stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Stock Quantity',
                          prefixIcon: Icon(Icons.inventory_2_outlined),
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final stock = int.tryParse(value ?? '');

                          if (stock == null || stock < 0) {
                            return 'Enter a valid stock quantity';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: priceController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Original Price',
                          prefixText: '₱ ',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          final price = double.tryParse(value ?? '');

                          if (price == null || price < 0) {
                            return 'Enter a valid price';
                          }

                          return null;
                        },
                      ),

                      const SizedBox(height: 14),

                      TextFormField(
                        controller: discountController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Discount Price (Optional)',
                          prefixText: '₱ ',
                          hintText: 'Leave empty for no discount',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return null;
                          }

                          final discount =
                              double.tryParse(value);

                          final price =
                              double.tryParse(priceController.text);

                          if (discount == null || discount < 0) {
                            return 'Enter a valid discount price';
                          }

                          if (price != null && discount > price) {
                            return 'Discount cannot exceed original price';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() => saving = true);

                          try {
                            await ProductDatabase.updateProduct(
                              productId: shoe.id,
                              stock: int.parse(stockController.text),
                              price: double.parse(priceController.text),
                              discountPrice:
                                  discountController.text.trim().isEmpty
                                      ? null
                                      : double.parse(
                                          discountController.text,
                                        ),
                            );

                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext, true);
                            }
                          } catch (e) {
                            setDialogState(() => saving = false);

                            if (dialogContext.mounted) {
                              ScaffoldMessenger.of(dialogContext)
                                  .showSnackBar(
                                SnackBar(
                                  content: Text('Update failed: $e'),
                                ),
                              );
                            }
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );

    stockController.dispose();
    priceController.dispose();
    discountController.dispose();

    if (result == true && mounted) {
      refreshProducts();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Product inventory updated successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Widget buildProductCard(Shoe shoe) {
    final lowStock = shoe.stock <= 20;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.network(
              shoe.image,
              width: 85,
              height: 85,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 85,
                  height: 85,
                  color: Colors.grey.shade100,
                  child: const Icon(Icons.image_not_supported),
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
                  shoe.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                Text(
                  shoe.brand,
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  '₱${shoe.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),

                if (shoe.discountPrice != null)
                  Text(
                    'Discount: ₱${shoe.discountPrice!.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 11,
                    ),
                  ),

                const SizedBox(height: 5),

                Row(
                  children: [
                    Icon(
                      lowStock
                          ? Icons.warning_amber_rounded
                          : Icons.inventory_2_outlined,
                      color: lowStock ? Colors.red : Colors.green,
                      size: 15,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${shoe.stock} pairs in stock',
                      style: TextStyle(
                        color: lowStock ? Colors.red : Colors.green,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () => editProduct(shoe),
            icon: Icon(
              Icons.edit_outlined,
              color: primaryColor,
            ),
            tooltip: 'Edit inventory',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Product Management',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Manage your shoes and inventory',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: refreshProducts,
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Refresh',
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.toLowerCase();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search products or brands...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: FutureBuilder<List<Shoe>>(
                future: productsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            color: Colors.red,
                            size: 40,
                          ),
                          const SizedBox(height: 10),
                          const Text('Failed to load products'),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: refreshProducts,
                            child: const Text('Try Again'),
                          ),
                        ],
                      ),
                    );
                  }

                  final products = snapshot.data ?? [];

                  final filteredProducts = products.where((shoe) {
                    return shoe.name.toLowerCase().contains(searchQuery) ||
                        shoe.brand.toLowerCase().contains(searchQuery);
                  }).toList();

                  if (filteredProducts.isEmpty) {
                    return const Center(
                      child: Text('No products found.'),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      refreshProducts();
                      await productsFuture;
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                      itemCount: filteredProducts.length,
                      itemBuilder: (context, index) {
                        return buildProductCard(
                          filteredProducts[index],
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
