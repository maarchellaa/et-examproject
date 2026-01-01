import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main.dart'; // Import untuk mengakses variabel global active_user

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  // Controller untuk input teks
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  
  // Pilihan Dropdown
  List<String> programOptions = [
    'Teknik Informatika', 
    'Sistem Informasi', 
    'Teknik Komputer', 
    'Lab Multimedia', 
    'Lab Jaringan'
  ];
  String? _selectedProgram; 

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  // Mengambil data awal dari SharedPreferences
  void _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _nameController.text = prefs.getString("user_name") ?? ''; 
      _bioController.text = prefs.getString("user_bio") ?? '';
      _selectedProgram = prefs.getString("user_program") ?? 'Teknik Informatika';
    });
  }

  // Fungsi untuk menyimpan data ke Database MySQL melalui PHP
  void _saveProfile() async {
    // Menampilkan loading indikator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Ganti localhost ke 10.0.2.2 untuk emulator atau IP laptop untuk device asli
    var url = Uri.parse("http://localhost/bertigadb/edit_profile.php");

    try {
      final response = await http.post(url, body: {
        "user_id": active_user, // Menggunakan Email/ID dari variabel global di main.dart
        "user_name": _nameController.text,
        "user_program": _selectedProgram ?? 'Teknik Informatika',
        "user_bio": _bioController.text,
      });

      // Tutup loading dialog
      if (!mounted) return;
      Navigator.pop(context);

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['result'] == "success") {
          // 1. Simpan perubahan secara lokal ke SharedPreferences
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString("user_name", _nameController.text);
          await prefs.setString("user_program", _selectedProgram!);
          await prefs.setString("user_bio", _bioController.text);
          
          // 2. Perbarui variabel global agar Drawer langsung berubah
          active_user_name = _nameController.text; 

          // 3. Tampilkan dialog sukses
          _showSuccessDialog();
        } else {
          _showSnackBar("Gagal: ${data['message']}", Colors.red);
        }
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Tutup loading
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
          content: const Text('Profil Anda telah diperbarui di database.'),
          actions: <Widget>[
            TextButton(
              child: const Text('OK'),
              onPressed: () {
                Navigator.of(dialogContext).pop(); // Tutup Dialog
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
            const Text('Informasi Profil', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const Divider(),
            const SizedBox(height: 10),

            _buildLabel('Nama Lengkap'),
            _buildTextField(_nameController, 'Masukkan nama lengkap'),
            const SizedBox(height: 20),

            _buildLabel('Program/Lab'),
            _buildDropdown(),
            const SizedBox(height: 20),

            _buildLabel('Biografi'),
            _buildBioField(_bioController, 'Tulis biografi Anda'),
            const SizedBox(height: 40),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: primaryColor),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('Batal', style: TextStyle(color: primaryColor)),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Simpan Perubahan', style: TextStyle(color: Colors.white)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget Helper untuk UI
  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(border: const OutlineInputBorder(), hintText: hint),
    );
  }

  Widget _buildBioField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      maxLines: 4,
      decoration: InputDecoration(border: const OutlineInputBorder(), hintText: hint),
    );
  }

  Widget _buildDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(4.0),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _selectedProgram,
          isExpanded: true,
          onChanged: (String? newValue) {
            setState(() => _selectedProgram = newValue);
          },
          items: programOptions.map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(value: value, child: Text(value));
          }).toList(),
        ),
      ),
    );
  }
}