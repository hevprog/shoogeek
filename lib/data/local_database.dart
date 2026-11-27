
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'package:shoogeek/models/cart_item.dart';
import 'package:shoogeek/data/shoe_model.dart';
import 'package:shoogeek/data/shoe_data.dart';

class CustomerDb {
  static final CustomerDb instance = CustomerDb._init();

  static Database? _database;

  CustomerDb._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('cart.db');
    return _database!;
  }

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
            selected_color TEXT NOT NULL,
            quantity INTEGER NOT NULL DEFAULT 1,
            UNIQUE(shoe_id, selected_size, selected_color)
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

    final maps = await db.query('cart');

    final List<CartItem> cartItems = [];

    for (final item in maps) {
      final shoe = getShoeById(item['shoe_id'] as int);

      if (shoe == null) continue;

      cartItems.add(
        CartItem(
          shoe: shoe,
          selectedSize: item['selected_size'] as int,
          selectedColor: item['selected_color'] as String,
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
    required String selectedColor,
    int quantity = 1,
  }) async {
    if (quantity <= 0) {
      throw ArgumentError('Quantity must be greater than zero.');
    }

    final db = await database;

    await db.rawInsert('''
      INSERT INTO cart (
        shoe_id,
        selected_size,
        selected_color,
        quantity
      )
      VALUES (?, ?, ?, ?)
      ON CONFLICT(shoe_id, selected_size, selected_color)
      DO UPDATE SET quantity = quantity + excluded.quantity
    ''', [
      shoeId,
      selectedSize,
      selectedColor,
      quantity,
    ]);
  }

  // UPDATE QUANTITY
  Future<void> updateQuantity({
    required int shoeId,
    required int selectedSize,
    required String selectedColor,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      await removeFromCart(
        shoeId: shoeId,
        selectedSize: selectedSize,
        selectedColor: selectedColor,
      );
      return;
    }

    final db = await database;

    await db.update(
      'cart',
      {'quantity': quantity},
      where: '''
        shoe_id = ?
        AND selected_size = ?
        AND selected_color = ?
      ''',
      whereArgs: [shoeId, selectedSize, selectedColor],
    );
  }

  // UPDATE SIZE
  Future<void> updateSize({
    required int shoeId,
    required int oldSize,
    required int newSize,
    required String selectedColor,
  }) async {
    if (oldSize == newSize) return;

    final db = await database;

    await db.transaction((txn) async {
      final oldItem = await txn.query(
        'cart',
        where: '''
          shoe_id = ?
          AND selected_size = ?
          AND selected_color = ?
        ''',
        whereArgs: [shoeId, oldSize, selectedColor],
      );

      if (oldItem.isEmpty) return;

      final existing = await txn.query(
        'cart',
        where: '''
          shoe_id = ?
          AND selected_size = ?
          AND selected_color = ?
        ''',
        whereArgs: [shoeId, newSize, selectedColor],
      );

      if (existing.isNotEmpty) {
        final oldQuantity = oldItem.first['quantity'] as int;
        final newQuantity = existing.first['quantity'] as int;

        await txn.update(
          'cart',
          {'quantity': newQuantity + oldQuantity},
          where: '''
            shoe_id = ?
            AND selected_size = ?
            AND selected_color = ?
          ''',
          whereArgs: [shoeId, newSize, selectedColor],
        );

        await txn.delete(
          'cart',
          where: '''
            shoe_id = ?
            AND selected_size = ?
            AND selected_color = ?
          ''',
          whereArgs: [shoeId, oldSize, selectedColor],
        );
      } else {
        await txn.update(
          'cart',
          {'selected_size': newSize},
          where: '''
            shoe_id = ?
            AND selected_size = ?
            AND selected_color = ?
          ''',
          whereArgs: [shoeId, oldSize, selectedColor],
        );
      }
    });
  }

  // REMOVE FROM CART
  Future<void> removeFromCart({
    required int shoeId,
    required int selectedSize,
    required String selectedColor,
  }) async {
    final db = await database;

    await db.delete(
      'cart',
      where: '''
        shoe_id = ?
        AND selected_size = ?
        AND selected_color = ?
      ''',
      whereArgs: [shoeId, selectedSize, selectedColor],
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
