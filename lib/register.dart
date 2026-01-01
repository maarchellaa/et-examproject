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

  void doRegister() async {
    var url = Uri.parse("http://localhost/bertigadb/register.php");

    try {
      var response = await http.post(url, body: {
        "user_id": _emailController.text,      // Digunakan sebagai ID unik login
        "user_password": _passwordController.text,
        "user_name": _namaController.text,
        "user_nrp": _nrpController.text,
      });

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['result'] == "success") {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Pendaftaran Berhasil!")));
          Navigator.pop(context); // Kembali ke Login
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(data['message'])));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal terhubung ke server")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Register')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(controller: _namaController, decoration: InputDecoration(labelText: 'Nama Lengkap', border: OutlineInputBorder())),
            SizedBox(height: 10),
            TextField(controller: _nrpController, decoration: InputDecoration(labelText: 'NRP', border: OutlineInputBorder())),
            SizedBox(height: 10),
            TextField(controller: _emailController, decoration: InputDecoration(labelText: 'Email', border: OutlineInputBorder())),
            SizedBox(height: 10),
            TextField(controller: _passwordController, obscureText: true, decoration: InputDecoration(labelText: 'Password', border: OutlineInputBorder())),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: doRegister,
                style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1A1A30)),
                child: Text('Register', style: TextStyle(color: Colors.white, fontSize: 18)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}