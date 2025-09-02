import 'package:districtbuzz/pages/video_uploader.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final user = FirebaseAuth.instance.currentUser;

  signout() async {
    await FirebaseAuth.instance.signOut();
  }

  // Navigate to next screen
  void goToNextPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MediaUploader()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("HomePage")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${user!.email}'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: goToNextPage,
              child: const Text("Upload Video"),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: (() => signout()),
        child: const Icon(Icons.logout_rounded),
      ),
    );
  }
}

