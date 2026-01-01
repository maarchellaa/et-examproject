import 'package:flutter/material.dart';
import 'class/student.dart'; 

class DetailScreen extends StatelessWidget {
  final Student student;
  
  const DetailScreen({super.key, required this.student});

// ALERT ' BERHASIL BLABLA ' 
  void _showAddFriendDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          contentPadding: const EdgeInsets.only(top: 20, left: 24, right: 24, bottom: 10),
          title: const Text('Berhasil', textAlign: TextAlign.center, style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                '${student.name} berhasil ditambahkan sebagai teman!',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
            ],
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
                onPressed: () {
                  Navigator.of(dialogContext).pop(); 
                },
              ),
            ),
          ],
        );
      },
    );
  }
// BUAT HIAS UI LABEL NYA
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
            
            //BAGIAN ISI DETAIL NYA
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Center(
                  child: Column(
                    children: [
                      // FOTO
                      CircleAvatar(
                        radius: 60,
                        backgroundImage: NetworkImage(student.photoUrl),
                      ),
                      const SizedBox(height: 20),
                      //NAMA
                      Text(
                        student.name,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 5),
                      // NRP 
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

            //BAGIAN INFORMASI
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // PROGRAM
                    _buildInfoRow('Program/Lab', student.program),
                    
              
                    Divider(color: Colors.grey.shade300, height: 1),
                    const SizedBox(height: 15),

                    // BIOGRAFI
                    _buildInfoRow('Biografi', student.bio),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddFriendDialog(context),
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