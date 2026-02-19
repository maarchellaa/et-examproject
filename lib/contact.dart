import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main.dart';
import 'class/student.dart';
import 'detail_screen.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  List<Student> contacts = [];

  @override
  void initState() {
    super.initState();
    fetchContacts();
  }

  Future<void> fetchContacts() async {
    var url = Uri.parse("http://localhost/bertigadb/get_contacts.php?user_id=$activeUserId");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        if (data['result'] == "success") {
          List<Student> tempList = [];
          for (var item in data['data']) {
            tempList.add(Student(
            id: int.parse(item['id'].toString()), // ✅ AMBIL ID
            nrp: item['nrp'],
            name: item['name'],
            program: item['program'] ?? "Teknik Informatika",
            bio: item['bio'] ?? "",
            photoUrl: item['photoUrl'] ?? "https://i.pravatar.cc/150",
          ));

          }
          setState(() {
            contacts = tempList;
          });
        }
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Daftar Kontak", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color.fromARGB(255, 137, 137, 240),
      ),
      body: contacts.isEmpty
          ? const Center(child: Text("Belum ada kontak."))
          : ListView.builder(
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final student = contacts[index];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading: CircleAvatar(backgroundImage: NetworkImage(student.photoUrl)),
                    title: Text(student.name),
                    subtitle: Text(student.nrp),
                    trailing: ElevatedButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(
                          builder: (context) => DetailScreen(student: student),
                        ));
                      },
                      child: const Text("Lihat Profil"),
                    ),
                  ),
                );
              },
            ),
    );
  }
}