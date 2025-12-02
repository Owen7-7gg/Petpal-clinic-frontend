import 'package:flutter/material.dart';

import 'models/user.dart';
import 'auth_screen.dart';
import 'user_screen.dart';
import 'admin_screen.dart';

void main() {
  runApp(const PetClinicApp());
}

class PetClinicApp extends StatefulWidget {
  const PetClinicApp({super.key});

  @override
  State<PetClinicApp> createState() => _PetClinicAppState();
}

class _PetClinicAppState extends State<PetClinicApp> {
  AppUser? _currentUser;

  void _onLogin(AppUser user) {
    setState(() {
      _currentUser = user;
    });
  }

  void _onLogout() {
    setState(() {
      _currentUser = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pet Clinic',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: _currentUser == null
          ? AuthScreen(onLogin: _onLogin)
          : _currentUser!.role == 'admin'
          ? AdminHomeScreen(user: _currentUser!, onLogout: _onLogout)
          : UserHomeScreen(user: _currentUser!, onLogout: _onLogout),
    );
  }
}
