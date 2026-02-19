import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'class/student.dart';
import 'login.dart';
import 'editprofile.dart';
import 'detail_screen.dart';
import 'contact.dart';
import 'request.dart';

// Variabel Global untuk sesi user
int activeUserId = 0;        
String activeUserEmail = ""; 
String activeUserName = "";


Future<int> checkUser() async {
  final prefs = await SharedPreferences.getInstance();
  activeUserId = prefs.getInt("user_id") ?? 0;
  activeUserEmail = prefs.getString("user_email") ?? '';
  activeUserName = prefs.getString("user_name") ?? 'Pengguna Aplikasi';
  return activeUserId;
}


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  checkUser().then((int result) {
    if (result == 0) {
      runApp(MyLogin());
    } else {
      runApp(const MyApp());
    }
  });
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mini Project UAS',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1A1A30)),
        useMaterial3: true,
      ),
      routes: {
        '/': (context) => const MyHomePage(title: 'Daftar Mahasiswa'),
        '/edit': (context) => const EditProfileScreen(),
        '/contacts': (context) => const ContactScreen(),
        '/requests': (context) => const RequestScreen(),
      },
      initialRoute: '/',
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<Student> students = []; // List data mahasiswa
  final String _displayEmail = activeUserEmail;

  @override
  void initState() {
    super.initState();
    fetchStudents(); 
  }

  // Mengambil data dinamis dari PHP
  Future<void> fetchStudents() async {
    var url = Uri.parse("http://localhost/bertigadb/list_student.php?active_user=$activeUserId");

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
            students = tempList;
          });
        }
      }
    } catch (e) {
      debugPrint("Error fetching: $e");
    }
  }

  Widget _buildStudentCard(Student student) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 35,
              backgroundImage: NetworkImage(student.photoUrl),
            ),
            const SizedBox(height: 10),
            Text(
              student.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 5),
            Text(
              'NRP: ${student.nrp}',
              style: TextStyle(fontSize: 14, color: Colors.grey[700]),
            ),
            const SizedBox(height: 15),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DetailScreen(student: student),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1A1A30),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Lihat Detail Profil', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
// ===========================
// FUNCTION LOGOUT
// ===========================
  void doLogout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear(); 
    activeUserEmail = "";
    activeUserName = "";
    runApp(MyLogin()); 
  }

  Widget buildMyDrawer() {
    return Drawer(
      child: Column(
        children: <Widget>[
          UserAccountsDrawerHeader(
            accountName: Text(activeUserName),
            accountEmail: Text(_displayEmail),
            currentAccountPicture: const CircleAvatar(
              backgroundImage: NetworkImage("https://i.pravatar.cc/150"),
            ),
            decoration: const BoxDecoration(color: Color(0xFF1A1A30)),
          ),
          ListTile(
            title: const Text("Home"),
            leading: const Icon(Icons.home),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            title: const Text("Edit Profile"),
            leading: const Icon(Icons.person),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/edit');
            },
          ),
          ListTile(
            title: const Text("Contacts"),
            leading: const Icon(Icons.people),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/contacts');
            },
          ),
          ListTile(
            title: const Text("Requests"),
            leading: const Icon(Icons.notifications),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/requests');
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            iconColor: Colors.red,
            textColor: Colors.red,
            title: const Text("Logout"),
            leading: const Icon(Icons.logout),
            onTap: doLogout,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A30),
        title: Text(widget.title, style: const TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: buildMyDrawer(),
      body: students.isEmpty
          ? const Center(child: Text("Memuat data..."))
          : ListView.builder(
              itemCount: students.length,
              itemBuilder: (context, index) => _buildStudentCard(students[index]),
            ),
    );
  }
}