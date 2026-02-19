import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Register extends StatefulWidget {
  @override
  _RegisterState createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _nrpController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  void doRegister() async {
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Konfirmasi password tidak cocok!"), backgroundColor: Colors.red),
      );
      return;
    }
    var url = Uri.parse("http://localhost/bertigadb/register.php");

    try {
      var response = await http.post(url, body: {
        "user_email": _emailController.text,
        "user_password": _passwordController.text,
        "user_name": _namaController.text,
        "user_nrp": _nrpController.text,
        "user_program": "Umum", 
        "user_bio": "Halo! Saya mahasiswa baru.", 
        "user_photo": "https://i.pravatar.cc/150" 
      });

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body.trim()); 
        
        if (data['result'] == "success") {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Pendaftaran Berhasil!")));
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'])));
        }
      }
    } catch (e) {
      debugPrint("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal terhubung ke server")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Register Mahasiswa'),
        backgroundColor: const Color(0xFF1A1A30),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _namaController, decoration: const InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: _nrpController, decoration: const InputDecoration(labelText: 'NRP', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            const SizedBox(height: 10),
            TextField(
              controller: _passwordController, 
              obscureText: true, 
              decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder())
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _confirmPasswordController, 
              obscureText: true, 
              decoration: const InputDecoration(labelText: 'Konfirmasi Password', border: OutlineInputBorder())
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: doRegister,
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A1A30)),
                child: const Text('Register', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}