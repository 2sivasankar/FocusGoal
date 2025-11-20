import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';

import 'package:go_router/go_router.dart';

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _nameController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  File? _imageFile;
  Uint8List? _webImage; // For web
  @override
  void initState() {
    super.initState();
    final user = _auth.currentUser;

    // Pre-fill the fields with existing data
    _nameController.text = user?.displayName ?? "";
  }

  Future<void> pickImage() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true, // IMPORTANT for Web
    );

    if (result != null && result.files.isNotEmpty) {
      if (kIsWeb) {
        // For web, store bytes
        setState(() {
          _webImage = result.files.first.bytes;
        });
      } else {
        // For Android/iOS/Windows/Linux/Mac
        setState(() {
          _imageFile = File(result.files.first.path!);
        });
      }
    }
  }

  Future<void> saveProfile() async {
    final user = _auth.currentUser;

    if (user == null) return;

    String newName = _nameController.text.trim();

    // Update display name in Firebase Auth
    await user.updateDisplayName(newName);

    // Update user data in Firestore
    await FirebaseFirestore.instance.collection("users").doc(user.uid).update({
      "displayName": newName,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Profile updated successfully!")),
    );

    // 🔥 FIX: Prevent Flutter Web crash with async pop
    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Edit Profile"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ⭐ Profile Picture
            GestureDetector(
              onTap: pickImage,
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.grey.shade300,
                backgroundImage: _webImage != null
                    ? MemoryImage(_webImage!) // Web
                    : (_imageFile != null
                          ? FileImage(_imageFile!)
                                as ImageProvider // Mobile/Desktop
                          : (user?.photoURL != null
                                ? NetworkImage(
                                    user!.photoURL!,
                                  ) // Existing photo
                                : null)),
                child:
                    (user?.photoURL == null &&
                        _imageFile == null &&
                        _webImage == null)
                    ? const Icon(Icons.person, size: 50)
                    : null,
              ),
            ),

            const SizedBox(height: 30),

            // ⭐ Full Name
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Full Name",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: saveProfile,
                child: const Text(
                  "Save Changes",
                  style: TextStyle(fontSize: 18),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
