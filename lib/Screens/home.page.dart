import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_application_test/Screens/chatbot.page.dart';

import 'dart:convert';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final User? user = FirebaseAuth.instance.currentUser;

  String? _profileImageBase64;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('user_profiles')
            .doc(user!.uid)
            .get();

        if (doc.exists && doc.data()?['profileImage'] != null) {
          setState(() {
            _profileImageBase64 = doc.data()?['profileImage'];
          });
        }
      } catch (e) {
        print('Erreur chargement profil: $e');
      }
    }
  }

  Future<void> _changeProfilePicture() async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 300,
      maxHeight: 300,
      imageQuality: 70,
    );

    if (image != null && user != null) {
      setState(() => _isLoading = true);

      try {
        final bytes = await image.readAsBytes();
        final base64Image = base64Encode(bytes);

        await FirebaseFirestore.instance
            .collection('user_profiles')
            .doc(user!.uid)
            .set({
              'profileImage': base64Image,
              'userId': user!.uid,
              'email': user!.email,
              'displayName': user!.displayName ?? 'Utilisateur',
              'updatedAt': FieldValue.serverTimestamp(),
            }, SetOptions(merge: true));

        setState(() {
          _profileImageBase64 = base64Image;
          _isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Photo sauvegardée!'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        setState(() => _isLoading = false);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  String _getDisplayName() {
    if (user?.displayName != null && user!.displayName!.isNotEmpty) {
      return user!.displayName!;
    }
    if (user?.email != null) {
      return user!.email!.split('@')[0];
    }
    return "Utilisateur";
  }

  String _formatEmail(String email) {
    if (email.length > 25) {
      return email.substring(0, 25) + "...";
    }
    return email;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        title: const Text(
          "Home Page",
          style: TextStyle(
            color: Colors.white,
            fontSize: 40,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),

      body: const Center(
        child: Text(
          "Welcome to the Home Page",
          style: TextStyle(color: Colors.indigo, fontSize: 50),
        ),
      ),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // Header Drawer
            Container(
              height: 170,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blueAccent, Colors.greenAccent],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            GestureDetector(
                              onTap: _isLoading ? null : _changeProfilePicture,
                              child: CircleAvatar(
                                radius: 28,
                                backgroundImage: _profileImageBase64 != null
                                    ? MemoryImage(
                                        base64Decode(_profileImageBase64!),
                                      )
                                    : null,
                                backgroundColor: Colors.white24,
                                child: _profileImageBase64 == null
                                    ? const Icon(
                                        Icons.person,
                                        color: Colors.white,
                                      )
                                    : null,
                              ),
                            ),

                            if (_isLoading)
                              const SizedBox(
                                width: 56,
                                height: 56,
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation(
                                    Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 12),

                        // Nom + Email
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getDisplayName(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                user?.email != null
                                    ? _formatEmail(user!.email!)
                                    : "Non connecté",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Button Change picture
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _isLoading ? null : _changeProfilePicture,
                        icon: const Icon(Icons.camera_alt, size: 14),
                        label: Text(
                          _isLoading ? "Chargement..." : "Changer photo",
                          style: const TextStyle(fontSize: 12),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white30,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 6),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Items
            ListTile(
              leading: const Icon(
                Icons.coronavirus_rounded,
                color: Colors.green,
                size: 30,
              ),
              title: const Text(
                "Covid Tracker",
                style: TextStyle(fontSize: 20),
              ),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),

            ListTile(
              leading: const Icon(Icons.chat, color: Colors.purple, size: 30),
              title: const Text("EMSI ChatBot", style: TextStyle(fontSize: 20)),
              onTap: () {
                // Ferme le drawer
                Navigator.pop(context);
                // Puis navigue vers la page Chatbot
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatbotPage()),
                );
              },
            ),

            const Divider(),

            ListTile(
              leading: const Icon(Icons.person, color: Colors.teal, size: 30),
              title: const Text("Profile", style: TextStyle(fontSize: 20)),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),

            ListTile(
              leading: const Icon(Icons.settings, color: Colors.blue, size: 30),
              title: const Text("Settings", style: TextStyle(fontSize: 20)),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.orange, size: 30),
              title: const Text("Logout", style: TextStyle(fontSize: 20)),
              onTap: () => Navigator.pop(context),
            ),
            const Divider(),
          ],
        ),
      ),
    );
  }
}
