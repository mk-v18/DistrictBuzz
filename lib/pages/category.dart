import 'package:districtbuzz/categorypages/alert.dart';
import 'package:districtbuzz/categorypages/emergency.dart';
import 'package:districtbuzz/categorypages/event.dart';
import 'package:districtbuzz/categorypages/job.dart';
import 'package:districtbuzz/categorypages/places.dart';
import 'package:districtbuzz/categorypages/promotion.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart'; // ✅ Import
import '../categorypages/post.dart';

class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadBannerAd();
  }

  void _loadBannerAd() {
    _bannerAd = BannerAd(
      adUnitId: "ca-app-pub-3940256099942544/6300978111", // ✅ Test ID (replace with real one)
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
          debugPrint("❌ Failed to load banner ad: $error");
        },
      ),
    )..load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  // Navigation function
  void navigateToPage(BuildContext context, String pageName) {
    Widget page;
    switch (pageName) {
      case "JOBS":
        page = const JobsPage();
        break;
      case "EVENTS":
        page = const EventsPage();
        break;
      case "PROMOTIONS":
        page = const PromotionsPage();
        break;
      case "EMERGENCY":
        page = const EmergencyPage();
        break;
      case "PLACES":
        page = const PlacesPage();
        break;
      case "ALERTS":
        page = const AlertsPage();
        break;
      default:
        page = Scaffold(
          appBar: AppBar(title: Text(pageName)),
          body: Center(child: Text("Welcome to $pageName")),
        );
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "All Events",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // ✅ Banner Ad in place of grey box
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
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text("Loading Ad..."),
              ),

            const SizedBox(height: 12),

            // Create Post Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6600),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const CreatePostScreen(),
                    ),
                  );
                },
                child: const Text(
                  "Create Post",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Category Cards Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: width < 600 ? 2 : 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.8, // ✅ Reduced height
              children: [
                buildCategoryCard(context, "JOBS", "assets/images/job.png"),
                buildCategoryCard(context, "EVENTS", "assets/images/event.png"),
                buildCategoryCard(context, "PROMOTIONS", "assets/images/promotion.png"),
                buildCategoryCard(context, "EMERGENCY", "assets/images/emergency.png"),
                buildCategoryCard(context, "PLACES", "assets/images/place.png"),
                buildCategoryCard(context, "ALERTS", "assets/images/alert.png"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Category Card Widget
  Widget buildCategoryCard(BuildContext context, String title, String imagePath) {
    return GestureDetector(
      onTap: () {
        navigateToPage(context, title);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          image: DecorationImage(
            image: AssetImage(imagePath),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.black.withOpacity(0.35),
              BlendMode.darken,
            ),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }
}
