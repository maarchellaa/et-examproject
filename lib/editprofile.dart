import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'main.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  
  String? _selectedProgram;
  List<String> programOptions = [
    'Teknik Informatika', 
    'Sistem Informasi', 
    'Teknik Komputer', 
    'Lab Multimedia', 
    'Lab Jaringan'
  ];

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // Memuat data dari SharedPreferences agar form terisi data saat ini 
  void _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString("user_name") ?? ''; 
      _bioController.text = prefs.getString("user_bio") ?? '';
      _selectedProgram = prefs.getString("user_program");
      
      if (_selectedProgram == null || !programOptions.contains(_selectedProgram)) {
        _selectedProgram = programOptions[0];
      }
    });
  }

  // Fungsi menyimpan perubahan ke Database melalui PHP 
  void _saveProfile() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    var url = Uri.parse("http://localhost/bertigadb/edit_profile.php");

    try {
      final response = await http.post(url, body: {
        "user_email": activeUserEmail,
        "user_name": _nameController.text,
        "user_program": _selectedProgram,
        "user_bio": _bioController.text,
      });

      if (!mounted) return;
      Navigator.pop(context);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body.trim());
        if (data['result'] == "success") {
          // 1. Simpan perubahan secara lokal 
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("user_name", _nameController.text);
          await prefs.setString("user_program", _selectedProgram!);
          await prefs.setString("user_bio", _bioController.text);
          
          // 2. Perbarui variabel global agar UI (Drawer) langsung berubah
          setState(() {
            activeUserName = _nameController.text; 
          });

          _showSuccessDialog();
        } else {
          _showSnackBar("Gagal: ${data['message']}", Colors.red);
        }
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); 
      _showSnackBar("Kesalahan koneksi: $e", Colors.red);
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Berhasil'),
          content: const Text('Profil Anda telah diperbarui.'),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(dialogContext).pop(); 
                Navigator.of(context).pop(true); // Kembali ke Home
              },
            ),
          ],
        );
      },
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Edit Informasi Akun', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            const SizedBox(height: 10),

            _buildLabel('Nama Lengkap'),
            TextField(controller: _nameController, decoration: const InputDecoration(border: OutlineInputBorder())),
            const SizedBox(height: 20),

            _buildLabel('Program/Lab'),
            DropdownButtonFormField<String>(
              value: _selectedProgram,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: programOptions.map((String value) {
                return DropdownMenuItem<String>(value: value, child: Text(value));
              }).toList(),
              onChanged: (newValue) => setState(() => _selectedProgram = newValue),
            ),
            const SizedBox(height: 20),

            _buildLabel('Biografi'),
            TextField(
              controller: _bioController, 
              maxLines: 3, 
              decoration: const InputDecoration(border: OutlineInputBorder())
            ),
            const SizedBox(height: 40),

            ElevatedButton(
              onPressed: _saveProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }
}