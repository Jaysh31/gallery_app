import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Who am I? uid comes from Firebase Anonymous Auth (stable id per install),
/// username is what the person typed on first launch.
class AuthProvider extends ChangeNotifier {
  String? uid;
  String? username;
  bool isLoading = true;

  AuthProvider() {
    _init();
  }

  Future<void> _init() async {
    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
    uid = user?.uid;
    final prefs = await SharedPreferences.getInstance();
    username = prefs.getString('username');
    isLoading = false;
    notifyListeners();
  }

  Future<void> setUsername(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', name.trim());
    username = name.trim();
    notifyListeners();
  }
}
