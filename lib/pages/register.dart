import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config.dart';

final storageReg = FlutterSecureStorage();

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passC = TextEditingController();

  Future<void> register() async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/register'),
      body: {
        'name': nameC.text,
        'email': emailC.text,
        'password': passC.text,
      },
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      final data = json.decode(res.body)['data'];
      final prefs = await SharedPreferences.getInstance();

      // simpan token di secure storage
      await storageReg.write(key: 'token', value: data['token']);

      // simpan data user di SharedPreferences (termasuk password sesuai permintaan)
      await prefs.setString('name', data['user']['name'] ?? '');
      await prefs.setString('email', data['user']['email'] ?? '');
      await prefs.setString('password', passC.text); // <-- WARNING: plaintext

      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // sederhana: tampilkan error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Register gagal (status ${res.statusCode})')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: nameC, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: emailC, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: passC, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: register, child: const Text('Register')),
            TextButton(onPressed: () => Navigator.pushReplacementNamed(context, '/login'), child: const Text('Login')),
          ],
        ),
      ),
    );
  }
}