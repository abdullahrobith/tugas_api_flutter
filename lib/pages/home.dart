import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final storageHome = FlutterSecureStorage();

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String name = '';
  String email = '';
  String password = '';
  String token = '';

  @override
  void initState() {
    super.initState();
    loadAll();
  }

  Future<void> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final t = await storageHome.read(key: 'token');

    setState(() {
      name = prefs.getString('name') ?? '';
      email = prefs.getString('email') ?? '';
      password = prefs.getString('password') ?? ''; // password dari prefs
      token = t ?? ''; // token dari secure storage
    });
  }

  Future<void> logout() async {
    await storageHome.delete(key: 'token');
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: $name'),
            const SizedBox(height: 6),
            Text('Email: $email'),
            const SizedBox(height: 6),
            Text('Password (stored): $password'), // tampilkan password
            const SizedBox(height: 6),
            Text('Token (secure): $token'), // tampilkan token
            const SizedBox(height: 20),
            ElevatedButton(onPressed: logout, child: const Text('Logout')),
          ],
        ),
      ),
    );
  }
}