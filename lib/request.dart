import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'main.dart';

class RequestScreen extends StatefulWidget {
  const RequestScreen({super.key});

  @override
  State<RequestScreen> createState() => _RequestScreenState();
}

class _RequestScreenState extends State<RequestScreen> {
  List requests = [];

  @override
  void initState() {
    super.initState();
    fetchRequests();
  }

  Future<void> fetchRequests() async {
    var url = Uri.parse("http://localhost/bertigadb/get_requests.php?user_id=$activeUserId");
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          requests = data['data'];
        });
      }
    } catch (e) {
      debugPrint("Error: $e");
    }
  }

  Future<void> respondRequest(int senderId, String action) async {
    var url = Uri.parse("http://localhost/bertigadb/respond_request.php");
    final response = await http.post(url, body: {
      "penerima_id": activeUserId.toString(),
      "pengirim_id": senderId.toString(),
      "action": action // 'approved' atau 'rejected'
    });
    debugPrint("RESPOND RESPONSE: ${response.body}");

    final data = jsonDecode(response.body);
    if (data['result'] == 'success') {
      fetchRequests(); // refresh list
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal: ${data['message']}")),
      );
    }}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Permintaan Koneksi"),
        backgroundColor: const Color.fromARGB(255, 127, 127, 223),
      ),
      body: requests.isEmpty
          ? const Center(child: Text("Tidak ada permintaan."))
          : ListView.builder(
              itemCount: requests.length,
              itemBuilder: (context, index) {
                var req = requests[index];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.person_add),
                    title: Text(req['user_name']),
                    subtitle: Text("NRP: ${req['user_nrp']}\n${req['user_program']}"),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // CENTANGGGG
                        IconButton(
                          icon: const Icon(Icons.check, color: Colors.green),
                          onPressed: () => respondRequest(req['user_id'], 'accepted'),
                        ),
                        // SILANGGG 
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () => respondRequest(req['user_id'], 'rejected'),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}