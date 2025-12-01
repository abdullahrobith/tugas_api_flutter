import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config.dart';

final storageLogin = FlutterSecureStorage();

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailC = TextEditingController();
  final passC = TextEditingController();

  Future<void> login() async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/login'),
      body: {
        'email': emailC.text,
        'password': passC.text,
      },
    );

    if (res.statusCode == 200) {
      final data = json.decode(res.body)['data'];
      final prefs = await SharedPreferences.getInstance();

      // simpan token di secure storage
      await storageLogin.write(key: 'token', value: data['token']);

      // simpan data user di SharedPreferences (termasuk password sesuai permintaan)
      await prefs.setString('name', data['user']['name'] ?? '');
      await prefs.setString('email', data['user']['email'] ?? '');
      await prefs.setString('password', passC.text); // <-- WARNING: plaintext

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Login gagal (status ${res.statusCode})')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: emailC, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: passC, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: login, child: const Text('Login')),
            TextButton(onPressed: () => Navigator.pushReplacementNamed(context, '/register'), child: const Text('Register')),
          ],
        ),
      ),
    );
  }
}