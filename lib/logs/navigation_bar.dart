import 'package:districtbuzz/pages/advertisment.dart';
import 'package:districtbuzz/pages/category.dart';
import 'package:districtbuzz/pages/homepage.dart';
import 'package:flutter/material.dart';

class CustomBottomNav extends StatefulWidget {
  const CustomBottomNav({super.key});

  @override
  State<CustomBottomNav> createState() => _CustomBottomNavState();
}

class _CustomBottomNavState extends State<CustomBottomNav> {
  int _selectedIndex = 0;

  final List<String> labels = ["Home", "Search", "Store", "Cart", "Profile"];
  final List<IconData> icons = [
    Icons.home,
    Icons.search,
    Icons.storefront,
    Icons.shopping_basket,
    Icons.person,
  ];

  // Pages for each tab
  final List<Widget> pages = [
    const Homepage(),
    const CategoriesPage(),
    const StorePage(),
    const AdvertisementPage(),
    const ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[_selectedIndex], // Show page based on index
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Color(0xFFFF6600), width: 1),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(icons.length, (index) {
            bool isSelected = _selectedIndex == index;

            if (index == 2) {
              // Middle Floating Button
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedIndex = index;
                  });
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 25),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Color(0xFFFF6600),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 2,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Icon(
                    icons[index],
                    color: Colors.white,
                    size: 28,
                  ),
                ),
              );
            }

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedIndex = index;
                });
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icons[index],
                    color: isSelected ? Color(0xFFFF6600) : Colors.grey,
                  ),
                  if (isSelected)
                    Text(
                      labels[index],
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFFFF6600),
                      ),
                    )
                ],
              ),
            );
          }),
        ),
      ),
    );
  }
}

// ----------------- Pages -----------------

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text("🔍 Search Page", style: TextStyle(fontSize: 24)),
    );
  }
}

class StorePage extends StatelessWidget {
  const StorePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text("🏪 Store Page", style: TextStyle(fontSize: 24)),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text("🛒 Cart Page", style: TextStyle(fontSize: 24)),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text("👤 Profile Page", style: TextStyle(fontSize: 24)),
    );
  }
}

