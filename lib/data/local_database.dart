
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'package:shoogeek/models/cart_item.dart';
import 'package:shoogeek/data/shoe_model.dart';
import 'package:shoogeek/data/shoe_data.dart';

class CustomerDb {
  static final CustomerDb instance = CustomerDb._init();

  static Database? _database;

  CustomerDb._init();

  // DATABASE INSTANCE
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('cart.db');
    return _database!;
  }

  // INITIALIZE DATABASE
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cart (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            shoe_id INTEGER NOT NULL,
            selected_size INTEGER NOT NULL,
            quantity INTEGER NOT NULL DEFAULT 1,
            UNIQUE(shoe_id, selected_size)
          )
        ''');
      },
    );
  }

  // GET SHOE BY ID
  Shoe? getShoeById(int id) {
    try {
      return ShoeData.shoes.firstWhere(
        (shoe) => shoe.id == id,
      );
    } catch (e) {
      return null;
    }
  }

  // GET CART
  Future<List<CartItem>> getCart() async {
    final db = await database;

    final List<Map<String, dynamic>> maps =
        await db.query('cart');

    final List<CartItem> cartItems = [];

    for (final item in maps) {
      final shoe = getShoeById(item['shoe_id'] as int);

      if (shoe == null) continue;

      cartItems.add(
        CartItem(
          shoe: shoe,
          selectedSize: item['selected_size'] as int,
          quantity: item['quantity'] as int,
        ),
      );
    }

    return cartItems;
  }

  // ADD TO CART
  Future<void> addToCart({
    required int shoeId,
    required int selectedSize,
    int quantity = 1,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be greater than zero.');
    }

    final db = await database;

    await db.rawInsert('''
      INSERT INTO cart (shoe_id, selected_size, quantity)
      VALUES (?, ?, ?)
      ON CONFLICT(shoe_id, selected_size)
      DO UPDATE SET quantity = quantity + excluded.quantity
    ''', [shoeId, selectedSize, quantity]);
  }

  // UPDATE QUANTITY
  Future<void> updateQuantity({
    required int shoeId,
    required int selectedSize,
    required int quantity,
  }) async {
    final db = await database;

    if (quantity <= 0) {
      await removeFromCart(
        shoeId: shoeId,
        selectedSize: selectedSize,
      );
      return;
    }

    await db.update(
      'cart',
      {'quantity': quantity},
      where: 'shoe_id = ? AND selected_size = ?',
      whereArgs: [shoeId, selectedSize],
    );
  }

  // UPDATE SIZE
  Future<void> updateSize({
    required int shoeId,
    required int oldSize,
    required int newSize,
  }) async {
    final db = await database;

    if (oldSize == newSize) return;

    await db.transaction((txn) async {
      final oldItem = await txn.query(
        'cart',
        where: 'shoe_id = ? AND selected_size = ?',
        whereArgs: [shoeId, oldSize],
      );

      if (oldItem.isEmpty) return;

      final existing = await txn.query(
        'cart',
        where: 'shoe_id = ? AND selected_size = ?',
        whereArgs: [shoeId, newSize],
      );

      if (existing.isNotEmpty) {
        final oldQuantity = oldItem.first['quantity'] as int;
        final newQuantity = existing.first['quantity'] as int;

        await txn.update(
          'cart',
          {'quantity': newQuantity + oldQuantity},
          where: 'shoe_id = ? AND selected_size = ?',
          whereArgs: [shoeId, newSize],
        );

        await txn.delete(
          'cart',
          where: 'shoe_id = ? AND selected_size = ?',
          whereArgs: [shoeId, oldSize],
        );
      } else {
        await txn.update(
          'cart',
          {'selected_size': newSize},
          where: 'shoe_id = ? AND selected_size = ?',
          whereArgs: [shoeId, oldSize],
        );
      }
    });
  }

  // REMOVE FROM CART
  Future<void> removeFromCart({
    required int shoeId,
    required int selectedSize,
  }) async {
    final db = await database;

    await db.delete(
      'cart',
      where: 'shoe_id = ? AND selected_size = ?',
      whereArgs: [shoeId, selectedSize],
    );
  }

  // CLEAR CART
  Future<void> clearCart() async {
    final db = await database;

    await db.delete('cart');
  }

  // CLOSE DATABASE
  Future<void> closeDatabase() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
