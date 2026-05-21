import 'dart:io';
import 'package:flutter/foundation.dart'; // Untuk kIsWeb
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../data/film_data.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = false;
  bool editMode = false;
  bool isLoading = true;

  String userName = 'Loading...';
  String fullName = 'Loading...';
  String email = '';
  String bio = '';
  int favoriteFilmCount = 0;

  final String _databaseURL = "https://cinevue-19e5e-default-rtdb.asia-southeast1.firebasedatabase.app/";
  final ImagePicker _picker = ImagePicker();
  File? _profileImage; // Untuk Mobile
  String? _webImage;   // Untuk Web

  late TextEditingController fullNameController;
  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController bioController;

  @override
  void initState() {
    super.initState();
    fullNameController = TextEditingController();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    bioController = TextEditingController();
    _checkAuthAndLoadData();
    _loadStoredImage();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    bioController.dispose();
    super.dispose();
  }

  // --- AMBIL DATA DARI DATABASE ---
  Future<void> _checkAuthAndLoadData() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      setState(() => isSignedIn = true);
      try {
        DatabaseReference userRef = FirebaseDatabase.instanceFor(
          app: FirebaseAuth.instance.app,
          databaseURL: _databaseURL,
        ).ref("users/${user.uid}");

        final snapshot = await userRef.get().timeout(const Duration(seconds: 10));

        if (snapshot.exists) {
          final data = snapshot.value as Map<dynamic, dynamic>;
          setState(() {
            fullName = data['name']?.toString() ?? 'No Name';
            userName = data['username']?.toString() ?? 'No Username';
            email = data['email']?.toString() ?? user.email ?? '';
            bio = data['bio']?.toString() ?? '-';
            
            fullNameController.text = fullName;
            usernameController.text = userName;
            emailController.text = email;
            bioController.text = bio;
          });
        }
      } catch (e) {
        debugPrint("Error Firebase: $e");
      }
    }
    await _loadFavoriteCount();
    if (mounted) setState(() => isLoading = false);
  }

  // --- LOGIKA IMAGE PICKER ---
  Future<void> _loadStoredImage() async {
    final prefs = await SharedPreferences.getInstance();
    final imagePath = prefs.getString('profile_image');
    if (imagePath != null) {
      setState(() {
        if (kIsWeb) {
          _webImage = imagePath;
        } else {
          _profileImage = File(imagePath);
        }
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (pickedFile != null) {
        final prefs = await SharedPreferences.getInstance();
        setState(() {
          if (kIsWeb) {
            _webImage = pickedFile.path;
          } else {
            _profileImage = File(pickedFile.path);
          }
        });
        await prefs.setString('profile_image', pickedFile.path);
      }
    } catch (e) {
      debugPrint("Error Picking Image: $e");
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () {
                _pickImage(ImageSource.gallery);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () {
                _pickImage(ImageSource.camera);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- LOGIKA FAVORIT & AUTH ---
  Future<void> _loadFavoriteCount() async {
    final prefs = await SharedPreferences.getInstance();
    int count = 0;
    for (final film in filmList) {
      if (prefs.getBool('favorite_${film.id}') ?? false) count++;
    }
    setState(() => favoriteFilmCount = count);
  }

  Future<void> _saveProfile() async {
    setState(() => isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseDatabase.instanceFor(
          app: FirebaseAuth.instance.app,
          databaseURL: _databaseURL,
        ).ref("users/${user.uid}").update({
          'name': fullNameController.text,
          'username': usernameController.text,
          'bio': bioController.text,
        });
        await _checkAuthAndLoadData();
        setState(() => editMode = false);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    }
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  if (isSignedIn) ...[
                    _buildEditButton(),
                    const SizedBox(height: 20),
                    editMode ? _buildEditFields() : _buildProfileDetails(),
                    const SizedBox(height: 30),
                    _buildSignOutButton(),
                  ] else ...[
                    const Center(child: Text("Silakan login terlebih dahulu")),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFE387), Color(0xFF83DAFF)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: 70,
              backgroundColor: Colors.white,
              backgroundImage: kIsWeb 
                ? (_webImage != null ? NetworkImage(_webImage!) : null) as ImageProvider?
                : (_profileImage != null ? FileImage(_profileImage!) : null),
              child: (_profileImage == null && _webImage == null)
                  ? const Icon(Icons.person, size: 80, color: Colors.grey)
                  : null,
            ),
            if (isSignedIn)
              IconButton(
                onPressed: _showPickerOptions,
                icon: const CircleAvatar(
                  backgroundColor: Colors.blue,
                  child: Icon(Icons.camera_alt, color: Colors.white, size: 20),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => editMode ? _saveProfile() : setState(() => editMode = true),
        style: ElevatedButton.styleFrom(backgroundColor: editMode ? Colors.green : Colors.blue),
        child: Text(editMode ? "Simpan Perubahan" : "Edit Profil", style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildProfileDetails() {
    return Column(
      children: [
        _infoTile(Icons.badge, "Nama", fullName),
        _infoTile(Icons.alternate_email, "Username", userName),
        _infoTile(Icons.email, "Email", email),
        _infoTile(Icons.info_outline, "Bio", bio),
        _infoTile(Icons.favorite, "Total Favorit", "$favoriteFilmCount Film"),
      ],
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildEditFields() {
    return Column(
      children: [
        TextField(controller: fullNameController, decoration: const InputDecoration(labelText: "Nama Lengkap")),
        TextField(controller: usernameController, decoration: const InputDecoration(labelText: "Username")),
        TextField(controller: bioController, decoration: const InputDecoration(labelText: "Bio"), maxLines: 3),
      ],
    );
  }

  Widget _buildSignOutButton() {
    return OutlinedButton(
      onPressed: () => FirebaseAuth.instance.signOut().then((_) => Navigator.pushReplacementNamed(context, '/signin')),
      child: const Text("Sign Out", style: TextStyle(color: Colors.red)),
    );
  }
}