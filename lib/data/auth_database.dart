import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:flutter/foundation.dart';


class AuthDatabaseconfig {
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://jaxodmzyeejhuiyshjpb.supabase.co',
      publishableKey: 'sb_publishable_vJHwgWJ28s_-bKN4fMRFNg_eFbBmtFe',
    );
  }

  static SupabaseClient get client =>
      Supabase.instance.client;
}

class AuthController {
  static final supabase = AuthDatabaseconfig.client;

  // SIGN UP
  static Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    required String phone,
  }) async {
    await supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'phone': phone,
      },
    );
  }

  // LOGIN
  static Future<void> login({
    required String email,
    required String password,
  }) async {
    await supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // LOGOUT
  static Future<void> logout() async {
    await supabase.auth.signOut();
  }

  
  //Google login
  static Future<void> loginWithGoogle() async {
    final launched = await supabase.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: kIsWeb
          ? null
          : 'com.shoogeek://login-callback/',
      authScreenLaunchMode: kIsWeb
          ? LaunchMode.platformDefault
          : LaunchMode.externalApplication,
    );

    if (!launched) {
      throw Exception('Could not launch Google Sign-In');
    }
  }
  
}

class DatabaseController {
  static final supabase = AuthDatabaseconfig.client;

  // GET CURRENT USER PROFILE
  static Future<Map<String, dynamic>?> getProfile() async {
    final user = supabase.auth.currentUser;

    if (user == null) return null;

    final response = await supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    return response;
  }

  // GET ALL PRODUCTS
  static Future<List<Map<String, dynamic>>> getProducts() async {
    final response = await supabase
        .from('products')
        .select();

    return List<Map<String, dynamic>>.from(response);
  }

  // GET CURRENT USER ROLE
  static Future<String?> getUserRole() async {
    final user = supabase.auth.currentUser;

    if (user == null) return null;

    final response = await supabase
        .from('profiles')
        .select('role')
        .eq('id', user.id)
        .maybeSingle();

    return response?['role'] as String?;
  }

  // UPDATE CURRENT USER PROFILE
static Future<void> updateProfile({
    required String fullName,
    required String phone,
  }) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('User is not logged in.');
    }

    await supabase
        .from('profiles')
        .update({
          'full_name': fullName,
          'phone': phone,
        })
        .eq('id', user.id);
  }
}
