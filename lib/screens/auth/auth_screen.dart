
import 'package:material_ui/material_ui.dart';

import 'package:shoogeek/screens/auth/login_screen.dart';





class AuthScreen extends StatelessWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Shoogeek',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF7043),
        ),
      ),
      home: const LoginPage(),
    );
  }
}

