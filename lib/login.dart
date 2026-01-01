import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'main.dart';
import 'register.dart'; // Pastikan sudah membuat file register.dart

class MyLogin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login',
      theme: ThemeData(primarySwatch: Colors.blue),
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
  String _error_login = "";

  void doLogin() async {
    // 💡 Gunakan 10.0.2.2 untuk emulator atau IP Laptop untuk HP fisik
    var url = Uri.parse("http://localhost/bertigadb/login.php"); 
    
    try {
      final response = await http.post(url, body: {
        'user_id': _emailController.text, 
        'user_password': _passwordController.text
      });

      if (response.statusCode == 200) {
        Map json = jsonDecode(response.body);
        if (json['result'] == 'success') {
          final prefs = await SharedPreferences.getInstance();
          prefs.setString("user_id", _emailController.text);
          prefs.setString("user_name", json['user_name']);
          
          // Memperbarui variabel global di main.dart jika ada
          active_user = _emailController.text;
          active_user_name = json['user_name'];

          main(); // Berpindah ke Home
        } else {
          setState(() {
            _error_login = json['message'] ?? "ID atau Password salah";
          });
        }
      } else {
        setState(() => _error_login = "Gagal terhubung ke server");
      }
    } catch (e) {
      setState(() => _error_login = "Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Login')),
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.all(20),
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(width: 1, color: Colors.grey.shade300),
            color: Colors.white,
            boxShadow: [BoxShadow(blurRadius: 5, color: Colors.grey.shade200)]
          ),
          child: Column(
            children: [
              Text('Login', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(height: 20),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: 'Email'),
              ),
              SizedBox(height: 15),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(border: OutlineInputBorder(), labelText: 'Password'),
              ),
              if (_error_login.isNotEmpty)
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Text(_error_login, style: TextStyle(color: Colors.red)),
                ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: doLogin,
                  style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1A1A30)),
                  child: Text('Login', style: TextStyle(fontSize: 20, color: Colors.white)),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (c) => Register())),
                child: Text('Belum punya akun? Register di sini'),
              )
            ],
          ),
        ),
      ),
    );
  }
}