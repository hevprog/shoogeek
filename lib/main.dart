import 'package:material_ui/material_ui.dart';



import 'package:shoogeek/screens/auth/auth_screen.dart';


import 'package:flutter/foundation.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart'; //For android
import 'package:shoogeek/data/local_database.dart';

import 'package:shoogeek/data/auth_database.dart';
import 'package:shoogeek/data/product_database.dart';

void main() async{

  WidgetsFlutterBinding.ensureInitialized();

  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  } else if (defaultTargetPlatform == TargetPlatform.windows ||
      defaultTargetPlatform == TargetPlatform.linux ||
      defaultTargetPlatform == TargetPlatform.macOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await CustomerDb.instance.clearCart();

  await AuthDatabaseconfig.initialize();
  await ProductDatabase.initializeInventory();

  runApp(const AuthScreen());
}
