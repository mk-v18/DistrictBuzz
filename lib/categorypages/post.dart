import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  String? selectedValue;
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  // Controllers
  final companyController = TextEditingController();
  final jobTitleController = TextEditingController();
  final jobDescController = TextEditingController();
  final locationController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final salaryController = TextEditingController();
  String? requiredCandidates;
  String? modeOfWork;
  File? _imageFile;

  final picker = ImagePicker();

  final List<String> options = ["Job", "Events", "Emergency", "Alerts"];

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  /// Load Banner Ad
  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: "ca-app-pub-3940256099942544/6300978111", // Test Ad ID
      size: AdSize.largeBanner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          setState(() {
            _isAdLoaded = true;
          });
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          debugPrint("❌ BannerAd failed: $error");
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  /// Pick image from gallery
  Future<void> _pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _imageFile = File(picked.path);
      });
    }
  }

  /// Upload job data to Firestore
  Future<void> _postJob() async {
    try {
      String? imageUrl;

      // Upload image if selected
      if (_imageFile != null) {
        final ref = FirebaseStorage.instance
            .ref()
            .child("jobs")
            .child("${DateTime.now().millisecondsSinceEpoch}.jpg");
        await ref.putFile(_imageFile!);
        imageUrl = await ref.getDownloadURL();
      }

      // Store data in Firestore
      await FirebaseFirestore.instance.collection("jobs").add({
        "companyName": companyController.text,
        "jobTitle": jobTitleController.text,
        "jobDescription": jobDescController.text,
        "location": locationController.text,
        "mobile": mobileController.text,
        "email": emailController.text,
        "salaryRange": salaryController.text,
        "requiredCandidates": requiredCandidates,
        "modeOfWork": modeOfWork,
        "imageUrl": imageUrl,
        "createdAt": FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Job Posted Successfully")),
      );

      // Clear fields
      companyController.clear();
      jobTitleController.clear();
      jobDescController.clear();
      locationController.clear();
      mobileController.clear();
      emailController.clear();
      salaryController.clear();
      setState(() {
        requiredCandidates = null;
        modeOfWork = null;
        _imageFile = null;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ Failed: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: size.width * 0.04,
            vertical: size.height * 0.02,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Text(
                  "Create Post",
                  style: TextStyle(
                    fontSize: size.width * 0.07,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Banner Ad
              if (_isAdLoaded)
                SizedBox(
                  height: _bannerAd!.size.height.toDouble(),
                  width: _bannerAd!.size.width.toDouble(),
                  child: AdWidget(ad: _bannerAd!),
                )
              else
                Container(
                  height: 80,
                  width: double.infinity,
                  alignment: Alignment.center,
                  child: const Text("Loading Ad..."),
                ),

              const SizedBox(height: 20),

              // Dropdown
              Container(
                padding: EdgeInsets.symmetric(horizontal: size.width * 0.04),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.deepOrange),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedValue,
                    hint: const Text("Select Option"),
                    isExpanded: true,
                    icon: const Icon(Icons.arrow_drop_down,
                        color: Colors.deepOrange),
                    items: options.map((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() {
                        selectedValue = newValue;
                      });
                    },
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Show Job form
              if (selectedValue == "Job") _buildJobForm(size),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildJobForm(Size size) {
    InputDecoration _inputDecoration(String label) {
      return InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.deepOrange),
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Text(
            "Job Description",
            style: TextStyle(
              fontSize: size.width * 0.06,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 16),

        TextField(controller: companyController, decoration: _inputDecoration("Company Name")),
        const SizedBox(height: 12),

        TextField(controller: jobTitleController, decoration: _inputDecoration("Job Title")),
        const SizedBox(height: 12),

        TextField(
          controller: jobDescController,
          decoration: _inputDecoration("Job Description"),
          maxLines: 4,
        ),
        const SizedBox(height: 12),

        TextField(controller: locationController, decoration: _inputDecoration("Location")),
        const SizedBox(height: 12),

        TextField(
          controller: mobileController,
          decoration: _inputDecoration("Mobile Number (optional)"),
          keyboardType: TextInputType.phone,
        ),
        const SizedBox(height: 12),

        TextField(
          controller: emailController,
          decoration: _inputDecoration("Email"),
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 12),

        TextField(controller: salaryController, decoration: _inputDecoration("Salary Range")),
        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: requiredCandidates,
          decoration: _inputDecoration("Required Candidates"),
          items: ["1-5", "5-10", "10+"].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (value) => setState(() => requiredCandidates = value),
        ),
        const SizedBox(height: 12),

        DropdownButtonFormField<String>(
          value: modeOfWork,
          decoration: _inputDecoration("Mode of Work"),
          items: ["Remote", "On-Site", "Hybrid"].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (value) => setState(() => modeOfWork = value),
        ),
        const SizedBox(height: 12),

        // Upload Button
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.deepOrange),
            minimumSize: Size(double.infinity, 50),
          ),
          onPressed: _pickImage,
          child: Text(
            _imageFile == null ? "Upload Image" : "✅ Image Selected",
            style: const TextStyle(color: Colors.deepOrange),
          ),
        ),
        const SizedBox(height: 20),

        // Post Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.deepOrange,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: _postJob,
            child: const Text(
              "Post Job",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
