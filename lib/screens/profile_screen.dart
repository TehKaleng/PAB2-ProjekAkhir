import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:riview_game/widgets/profile_info_item.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/crypto_helper.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = true;
  String userName = '';
  String fullName = '';
  int favoriteFilmCount = 0;

  final ImagePicker _picker = ImagePicker();
  File? _profileImage;

  bool get _supportsImagePicker =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    final encryptedUsername = prefs.getString('username');
    final encryptedName = prefs.getString('name');
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    setState(() {
      isSignedIn = signedIn;

      if (encryptedUsername != null && encryptedUsername.isNotEmpty) {
        userName = CryptoHelper.decrypt(encryptedUsername);
      }

      if (encryptedName != null && encryptedName.isNotEmpty) {
        fullName = CryptoHelper.decrypt(encryptedName);
      }
    });
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('profile_image_path');

    if (path != null && path.isNotEmpty) {
      setState(() {
        _profileImage = File(path);
      });
    }
  }

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _profileImage = File(pickedFile.path);
      });
      await prefs.setString('profile_image_path', pickedFile.path);
    }
  }

  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ListTile(title: Text('Pilih Sumber Gambar')),
          ListTile(
            leading: const Icon(Icons.photo),
            title: const Text('Galeri'),
            onTap: () {
              Navigator.pop(context);
              _getImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Kamera'),
            onTap: () {
              Navigator.pop(context);
              _getImage(ImageSource.camera);
            },
          ),
        ],
      ),
    );
  }

  void signIn() {
    Navigator.pushNamed(context, '/signin');
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);

    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/signin');
  }

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadProfileImage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // BACKGROUND
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Color.fromARGB(255, 131, 218, 255),
                  Color.fromARGB(255, 255, 227, 135),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const SizedBox(height: 140),

                // AVATAR BESAR
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 85,
                      backgroundColor: Colors.white,
                      backgroundImage: _profileImage != null
                          ? FileImage(_profileImage!)
                          : const AssetImage('assets/images/profile.jpg')
                                as ImageProvider,
                    ),
                    if (isSignedIn && _supportsImagePicker)
                      CircleAvatar(
                        backgroundColor: Colors.black54,
                        child: IconButton(
                          icon: const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                          ),
                          onPressed: _showPicker,
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 24),

                // INFO DALAM KOTAK
                ProfileMenuItem(
                  icon: Icons.lock, 
                  text: 'Pengguna: $userName',
                  color: const Color.fromARGB(255, 135, 99, 0),),

                ProfileMenuItem(
                  icon: Icons.person, 
                  text: 'Nama: $fullName',
                  color: Colors.blueAccent,),

                ProfileMenuItem(
                  icon: Icons.favorite,
                  text: 'Favorite: $favoriteFilmCount',
                  color: Colors.pinkAccent,
                ),


                const SizedBox(height: 30),

                // SIGN OUT / SIGN IN BUTTON
                SizedBox(
                  width: 160,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 232, 157),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      onPressed: isSignedIn ? signOut : signIn,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        isSignedIn ? 'Sign Out' : 'Sign In',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color.fromARGB(255, 32, 166, 223),
                        ),
                      ),
                    ),
                  ),
                ),

              ],
            ),
          ),
        ],
      ),
    );
  }
}

