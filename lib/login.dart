import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'register.dart';

class MyLogin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A1A30)),
        useMaterial3: true,
      ),
      home: Login(),
    );
  }
}

class Login extends StatefulWidget {
  @override
  _LoginState createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _errorLogin = "";

  void doLogin() async {
    var url = Uri.parse("http://localhost/bertigadb/login.php"); 
    
    try {
      final response = await http.post(url, body: {
        'user_email': _emailController.text,
        'user_password': _passwordController.text
      });

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body.trim()); 
        
        if (data['result'] == 'success') {
          final prefs = await SharedPreferences.getInstance();
          
          // Simpan user_id (int) dan data lainnya ke SharedPreferences 
          await prefs.setInt("user_id", int.parse(data['user_id'].toString()));
          await prefs.setString("user_name", data['user_name']);
          await prefs.setString("user_email", data['user_email']);

          // Update variabel global di main.dart
          activeUserEmail = data['user_email']; 
          activeUserName = data['user_name'];

          if (!mounted) return;
          main(); 
        } else {
          setState(() {
            _errorLogin = data['message'] ?? "Email atau Password salah";
          });
        }
      } else {
        setState(() => _errorLogin = "Gagal terhubung ke server");
      }
    } catch (e) {
      setState(() => _errorLogin = "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login Mahasiswa', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF1A1A30),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Selamat Datang', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 25),
                  TextField(
                    controller: _emailController,
                    decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Email'),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Password'),
                  ),
                  if (_errorLogin.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 15),
                      child: Text(_errorLogin, style: const TextStyle(color: Colors.red)),
                    ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: doLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A1A30),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Login', style: TextStyle(fontSize: 18, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextButton(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => Register())),
                    child: const Text('Belum punya akun? Register di sini'),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}