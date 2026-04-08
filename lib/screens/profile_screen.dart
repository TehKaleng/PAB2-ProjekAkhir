import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:riview_game/widgets/profile_info_item.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/crypto_helper.dart';
import '../data/film_data.dart';
//import '../models/film.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool isSignedIn = true;
  bool editMode = false;
  String userName = '';
  String fullName = '';
  String email = '';
  String bio = '';
  int favoriteFilmCount = 0;

  final ImagePicker _picker = ImagePicker();
  File? _profileImage;

  late TextEditingController fullNameController;
  late TextEditingController usernameController;
  late TextEditingController emailController;
  late TextEditingController bioController;

  bool get _supportsImagePicker =>
      !kIsWeb && (Platform.isAndroid || Platform.isIOS);

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();

    final encryptedUsername = prefs.getString('username');
    final encryptedName = prefs.getString('name');
    final encryptedEmail = prefs.getString('email');
    final encryptedBio = prefs.getString('bio');
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    int favoriteCount = 0;
    for (final film in filmList) {
      if (prefs.getBool('favorite_${film.id}') ?? false) {
        favoriteCount++;
      }
    }

    try {
      if (mounted) {
        setState(() {
          isSignedIn = signedIn;

          if (encryptedUsername != null && encryptedUsername.isNotEmpty) {
            userName = CryptoHelper.decrypt(encryptedUsername);
            usernameController.text = userName;
          }

          if (encryptedName != null && encryptedName.isNotEmpty) {
            fullName = CryptoHelper.decrypt(encryptedName);
            fullNameController.text = fullName;
          }

          if (encryptedEmail != null && encryptedEmail.isNotEmpty) {
            email = CryptoHelper.decrypt(encryptedEmail);
            emailController.text = email;
          }

          if (encryptedBio != null && encryptedBio.isNotEmpty) {
            bio = CryptoHelper.decrypt(encryptedBio);
            bioController.text = bio;
          }
          favoriteFilmCount = favoriteCount;
        });
      }
    } catch (e) {
      if (mounted) setState(() {
        favoriteFilmCount = favoriteCount;
      });
    }
  }

  Future<void> _loadProfileImage() async {
    final prefs = await SharedPreferences.getInstance();
    final path = prefs.getString('profile_image_path');

    if (path != null && path.isNotEmpty) {
      final imageFile = File(path);
      if (await imageFile.exists()) {
        if (mounted) {
          setState(() {
            _profileImage = imageFile;
          });
        }
      }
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
    fullNameController = TextEditingController();
    usernameController = TextEditingController();
    emailController = TextEditingController();
    bioController = TextEditingController();
    _loadUserData();
    _loadProfileImage();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    usernameController.dispose();
    emailController.dispose();
    bioController.dispose();
    super.dispose();
  }

  Future<void> _toggleEditMode() async {
    if (editMode) {
      // Save changes
      final prefs = await SharedPreferences.getInstance();

      final encryptedFullName = CryptoHelper.encrypt(fullNameController.text.trim());
      final encryptedUsername = CryptoHelper.encrypt(usernameController.text.trim());
      final encryptedEmail = emailController.text.trim().isEmpty ? null : CryptoHelper.encrypt(emailController.text.trim());
      final encryptedBio = bioController.text.trim().isEmpty ? null : CryptoHelper.encrypt(bioController.text.trim());

      await prefs.setString('name', encryptedFullName);
      await prefs.setString('username', encryptedUsername);
      if (encryptedEmail != null) {
        await prefs.setString('email', encryptedEmail);
      } else {
        await prefs.remove('email');
      }
      if (encryptedBio != null) {
        await prefs.setString('bio', encryptedBio);
      } else {
        await prefs.remove('bio');
      }

      if (mounted) {
        setState(() {
          fullName = fullNameController.text.trim();
          userName = usernameController.text.trim();
          email = emailController.text.trim();
          bio = bioController.text.trim();
          editMode = false;
        });
      }
    } else {
      setState(() {
        editMode = true;
      });
    }
  }

  Widget _buildEditField(IconData icon, String label, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(13),
            blurRadius: 10,
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: Colors.blue),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                            : null,
                        child: _profileImage == null ? const Icon(Icons.person, size: 100, color: Colors.grey) : null,
                      ),
                      if (isSignedIn && _supportsImagePicker)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircleAvatar(
                            backgroundColor: Colors.black54,
                            radius: 25,
                            child: IconButton(
                              icon: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                              ),
                              onPressed: _showPicker,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // EDIT TOGGLE BUTTON
                  if (isSignedIn)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: Icon(editMode ? Icons.save : Icons.edit),
                        label: Text(editMode ? 'Save Profile' : 'Edit Profile'),
                        onPressed: _toggleEditMode,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: editMode ? Colors.green : Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // PROFILE INFO - EDITABLE
                  if (!editMode) ...[
                    ProfileMenuItem(
                      icon: Icons.lock,
                      text: 'Username: $userName',
                      color: const Color.fromARGB(255, 135, 99, 0),
                    ),
                    ProfileMenuItem(
                      icon: Icons.person,
                      text: 'Full Name: $fullName',
                      color: Colors.blueAccent,
                    ),
                    ProfileMenuItem(
                      icon: Icons.email,
                      text: 'Email: ${email.isEmpty ? "Not set" : email}',
                      color: Colors.teal,
                    ),
                    ProfileMenuItem(
                      icon: Icons.info,
                      text: 'Bio: ${bio.isEmpty ? "Not set" : bio}',
                      color: Colors.purple,
                    ),
                    ProfileMenuItem(
                      icon: Icons.favorite,
                      text: 'Favorites: $favoriteFilmCount',
                      color: Colors.pinkAccent,
                    ),
                  ] else ...[
                    // EDIT FIELDS
                    _buildEditField(Icons.person, 'Full Name', fullNameController),
                    _buildEditField(Icons.account_circle, 'Username', usernameController),
                    _buildEditField(Icons.email, 'Email (optional)', emailController),
                    Container(
                      padding: const EdgeInsets.all(16),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: TextField(
                        controller: bioController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Bio',
                          hintText: 'Tell us about yourself...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ],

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
                            color: Colors.black.withAlpha(38),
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
                  const SizedBox(height: 20), // extra padding bottom
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

