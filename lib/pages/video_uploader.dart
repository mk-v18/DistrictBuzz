import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class MediaUploader extends StatefulWidget {
  const MediaUploader({Key? key}) : super(key: key);

  @override
  State<MediaUploader> createState() => _MediaUploaderState();
}

class _MediaUploaderState extends State<MediaUploader> {
  File? _file;
  String? _mediaType; // "image" or "video"
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  /// Request runtime permissions depending on Android version
  Future<void> _checkPermissions() async {
    bool granted = true;

    if (await Permission.photos.isDenied || await Permission.photos.isRestricted) {
      var status = await Permission.photos.request();
      if (!status.isGranted) granted = false;
    }

    if (await Permission.videos.isDenied || await Permission.videos.isRestricted) {
      var status = await Permission.videos.request();
      if (!status.isGranted) granted = false;
    }

    if (await Permission.storage.isDenied || await Permission.storage.isRestricted) {
      var status = await Permission.storage.request();
      if (!status.isGranted) granted = false;
    }

    if (await Permission.photos.isPermanentlyDenied ||
        await Permission.videos.isPermanentlyDenied ||
        await Permission.storage.isPermanentlyDenied) {
      await openAppSettings();
      granted = false;
    }

    if (!mounted) return;
    if (!granted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permissions are required to upload media")),
      );
    }
  }

  /// Pick image or video
  Future<void> _pickMedia(bool isImage) async {
    try {
      final XFile? file = isImage
          ? await _picker.pickImage(source: ImageSource.gallery)
          : await _picker.pickVideo(source: ImageSource.gallery);

      if (file != null) {
        setState(() {
          _file = File(file.path);
          _mediaType = isImage ? "image" : "video";
        });
      }
    } catch (e) {
      debugPrint("Error picking media: $e");
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to pick media: $e")),
      );
    }
  }

  /// Upload media to Firebase Storage + save metadata to Firestore
  Future<void> _uploadMedia() async {
    if (_file == null) return;

    try {
      final fileName =
          "${_mediaType}_${DateTime.now().millisecondsSinceEpoch}.${_mediaType == 'video' ? 'mp4' : 'jpg'}";
      final storageRef = FirebaseStorage.instance.ref().child("uploads/$fileName");

      // Upload to Firebase Storage
      await storageRef.putFile(_file!);

      // Get download URL
      final url = await storageRef.getDownloadURL();

      // Save metadata in Firestore
      await FirebaseFirestore.instance.collection("videos").add({
        "type": _mediaType,
        "url": url,
        "uploadedAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("$_mediaType uploaded successfully ✅")),
      );

      // Clear after upload
      setState(() {
        _file = null;
        _mediaType = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload failed ❌ $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Upload Media")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_file != null)
              _mediaType == "image"
                  ? Image.file(_file!, height: 200)
                  : const Icon(Icons.videocam, size: 120, color: Colors.blue),
            const SizedBox(height: 20),

            // Pick Image Button
            ElevatedButton.icon(
              onPressed: () => _pickMedia(true),
              icon: const Icon(Icons.photo),
              label: const Text("Pick Image"),
            ),
            const SizedBox(height: 10),

            // Pick Video Button
            ElevatedButton.icon(
              onPressed: () => _pickMedia(false),
              icon: const Icon(Icons.video_library),
              label: const Text("Pick Video"),
            ),
            const SizedBox(height: 20),

            // Upload Button
            ElevatedButton(
              onPressed: _file != null ? _uploadMedia : null,
              child: const Text("Upload"),
            ),
          ],
        ),
      ),
    );
  }
}
