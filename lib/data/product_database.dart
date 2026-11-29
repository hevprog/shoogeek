
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shoogeek/data/shoe_data.dart';
import 'package:shoogeek/data/shoe_model.dart';

class ProductDatabase {
  static final supabase = Supabase.instance.client;

  // INITIALIZE MISSING INVENTORY RECORDS
  static Future<void> initializeInventory() async {
    debugPrint('========== INITIALIZE INVENTORY ==========');

    try {
      debugPrint('Fetching existing inventory IDs...');

      final existing = await supabase
          .from('product_inventory')
          .select('product_id');

      final existingIds = existing
          .map((item) => (item['product_id'] as num).toInt())
          .toSet();

      debugPrint('Existing inventory records: ${existingIds.length}');

      final missingProducts = ShoeData.shoes
          .where((shoe) => !existingIds.contains(shoe.id))
          .map((shoe) => {
                'product_id': shoe.id,
                'stock': shoe.stock,
                'price': shoe.price,
                'discount_price': shoe.discountPrice,
              })
          .toList();

      debugPrint('Missing products: ${missingProducts.length}');

      if (missingProducts.isNotEmpty) {
        await supabase
            .from('product_inventory')
            .insert(missingProducts);

        debugPrint('Successfully initialized missing inventory.');
      } else {
        debugPrint('All inventory records already exist.');
      }
    } on PostgrestException catch (e) {
      debugPrint('INITIALIZE INVENTORY ERROR');
      debugPrint('Message: ${e.message}');
      debugPrint('Code: ${e.code}');
      debugPrint('Details: ${e.details}');
      debugPrint('Hint: ${e.hint}');
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('UNEXPECTED INVENTORY ERROR: $e');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  // GET ALL INVENTORY
  static Future<List<Map<String, dynamic>>> getInventory() async {
    debugPrint('========== GET INVENTORY ==========');

    try {
      debugPrint('Querying table: product_inventory');

      final response = await supabase
          .from('product_inventory')
          .select();

      final inventory =
          List<Map<String, dynamic>>.from(response);

      debugPrint('Inventory records retrieved: ${inventory.length}');

      for (final item in inventory) {
        debugPrint(
          'Product ID: ${item['product_id']} | '
          'Stock: ${item['stock']} | '
          'Price: ${item['price']} | '
          'Discount: ${item['discount_price']}',
        );
      }

      return inventory;
    } on PostgrestException catch (e) {
      debugPrint('GET INVENTORY ERROR');
      debugPrint('Message: ${e.message}');
      debugPrint('Code: ${e.code}');
      debugPrint('Details: ${e.details}');
      debugPrint('Hint: ${e.hint}');
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('UNEXPECTED GET INVENTORY ERROR: $e');
      debugPrint('$stackTrace');
      rethrow;
    }
  }

  // GET DASHBOARD STATISTICS
  static Future<Map<String, dynamic>> getDashboardStats() async {
    debugPrint('========== GET DASHBOARD STATS ==========');

    try {
      final inventory = await getInventory();

      final lowStockProducts = inventory
          .where((item) => (item['stock'] as num) <= 20)
          .toList();

      final outOfStock = inventory
          .where((item) => (item['stock'] as num) == 0)
          .length;

      final totalStock = inventory.fold<int>(
        0,
        (sum, item) => sum + (item['stock'] as num).toInt(),
      );

      final stats = {
        'totalProducts': inventory.length,
        'lowStockCount': lowStockProducts.length,
        'outOfStock': outOfStock,
        'totalStock': totalStock,
        'lowStockProducts': lowStockProducts,
      };

      debugPrint('Total products: ${stats['totalProducts']}');
      debugPrint('Low stock: ${stats['lowStockCount']}');
      debugPrint('Out of stock: ${stats['outOfStock']}');
      debugPrint('Total stock: ${stats['totalStock']}');

      return stats;
    } catch (e) {
      debugPrint('DASHBOARD STATS ERROR: $e');
      rethrow;
    }
  }

  // GET COMBINED PRODUCTS
  static Future<List<Shoe>> getProducts() async {
    debugPrint('========== GET PRODUCTS ==========');

    try {
      final inventory = await getInventory();

      final products = ShoeData.shoes.map((shoe) {
        final record = inventory.firstWhere(
          (item) =>
              (item['product_id'] as num).toInt() == shoe.id,
          orElse: () => {},
        );

        if (record.isEmpty) {
          debugPrint(
            'WARNING: No inventory found for ${shoe.name} '
            '(ID: ${shoe.id}). Using local defaults.',
          );
          return shoe;
        }

        return shoe.copyWith(
          stock: (record['stock'] as num).toInt(),
          price: (record['price'] as num).toDouble(),
          discountPrice: record['discount_price'] == null
              ? null
              : (record['discount_price'] as num).toDouble(),
          clearDiscountPrice: record['discount_price'] == null,
        );
      }).toList();

      debugPrint('Combined products: ${products.length}');

      return products;
    } catch (e) {
      debugPrint('GET PRODUCTS ERROR: $e');
      rethrow;
    }
  }

  // UPDATE STOCK AND PRICES
  static Future<void> updateProduct({
    required int productId,
    required int stock,
    required double price,
    required double? discountPrice,
  }) async {
    debugPrint('========== UPDATE PRODUCT ==========');
    debugPrint('Product ID: $productId');
    debugPrint('New stock: $stock');
    debugPrint('New price: $price');
    debugPrint('New discount: $discountPrice');

    try {
      final response = await supabase
          .from('product_inventory')
          .update({
            'stock': stock,
            'price': price,
            'discount_price': discountPrice,
          })
          .eq('product_id', productId)
          .select('product_id');

      if (response.isEmpty) {
        debugPrint(
          'WARNING: Update returned zero rows. '
          'Check product ID and UPDATE RLS policy.',
        );
        throw Exception(
          'No inventory record was updated for product ID $productId.',
        );
      }

      debugPrint('PRODUCT UPDATE SUCCESSFUL');
      debugPrint('Updated record: $response');
    } on PostgrestException catch (e) {
      debugPrint('PRODUCT UPDATE DATABASE ERROR');
      debugPrint('Message: ${e.message}');
      debugPrint('Code: ${e.code}');
      debugPrint('Details: ${e.details}');
      debugPrint('Hint: ${e.hint}');
      rethrow;
    } catch (e, stackTrace) {
      debugPrint('PRODUCT UPDATE ERROR: $e');
      debugPrint('$stackTrace');
      rethrow;
    }
  }
}
