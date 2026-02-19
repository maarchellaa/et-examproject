import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'class/student.dart';
import 'main.dart'; // Penting: untuk mengakses variabel global active_user

class DetailScreen extends StatelessWidget {
  final Student student;

  const DetailScreen({super.key, required this.student});

  // ==========================================
  // FUNGSI KIRIM PERMINTAAN KE DATABASE (API)
  // ==========================================
  void _addFriend(BuildContext context) async {
  var url = Uri.parse("http://localhost/bertigadb/add_friend.php");

  try {
    final response = await http.post(url, 
    body: {
  "user_id_pengirim": activeUserId.toString(),
  "user_id_penerima": student.id.toString(),
  }
    );

    if (response.statusCode == 200) {
      // Hilangkan spasi atau karakter aneh di awal/akhir respons
      String responseBody = response.body.trim();
      var data = jsonDecode(responseBody);
      
      if (data['result'] == "success") {
        // Tampilkan dialog sukses sesuai instruksi UAS
        _showAddFriendDialog(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal: ${data['message']}"))
        );
      }
    }
  } catch (e) {
    // Menampilkan error jika format JSON masih salah
    debugPrint("Error detail: $e");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Kesalahan format data server"))
    );
  }
}
  void _showSnackBar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  // ==========================================
  // DIALOG SUKSES (SESUAI INSTRUKSI UAS)
  // ==========================================
  void _showAddFriendDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          title: const Text(
            'Berhasil',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
          ),
          content: Text(
            'Permintaan pertemanan berhasil dikirim ke ${student.name}',
            textAlign: TextAlign.center,
          ),
          actions: <Widget>[
            Center(
              child: TextButton(
                style: TextButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                ),
                child: const Text('OK', style: TextStyle(color: Colors.white)),
                onPressed: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          ],
        );
      },
    );
  }

  // Helper UI untuk Baris Informasi
  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 15, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Profil', style: TextStyle(color: Colors.white)),
        backgroundColor: primaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: Colors.grey.shade100,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            // CARD FOTO DAN NAMA
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundImage: NetworkImage(student.photoUrl),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        student.name,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'NRP: ${student.nrp}',
                        style: TextStyle(fontSize: 15, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // CARD INFORMASI TAMBAHAN
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildInfoRow('Program/Lab', student.program),
                    Divider(color: Colors.grey.shade300, height: 1),
                    const SizedBox(height: 15),
                    _buildInfoRow('Biografi', student.bio),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      // FLOATING ACTION BUTTON UNTUK ADD FRIEND
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addFriend(context),
        backgroundColor: primaryColor,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.person_add,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }
}