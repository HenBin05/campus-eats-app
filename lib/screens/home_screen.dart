import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_nav.dart';
import 'stall_menu_screen.dart';
import 'orders_screen.dart';
import 'map_screen.dart';

// 1. CHANGED to StatefulWidget to handle category selection state
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // 2. Track the currently selected category
  String _selectedCategory = 'All';

  // Define our categories and their emojis cleanly
  final List<Map<String, String>> _categories = [
    {'name': 'All', 'emoji': '🍽️'},
    {'name': 'Malay', 'emoji': '🍛'},
    {'name': 'Chinese', 'emoji': '🥢'},
    {'name': 'Indian', 'emoji': '🫓'},
    {'name': 'Western', 'emoji': '🍔'},
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color primaryOrange = isDark
        ? const Color(0xFFFF9E79)
        : const Color(0xFFFF6B35); // DYNAMIC

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: const CustomBottomNav(activeIndex: 0),
      appBar: AppBar(
        backgroundColor: primaryOrange,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Good day,",
              style: TextStyle(
                color: Colors.white70,
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 2),
            StreamBuilder<DocumentSnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(FirebaseAuth.instance.currentUser!.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                String displayName = "Student";

                if (snapshot.hasData && snapshot.data!.exists) {
                  final data = snapshot.data!.data() as Map<String, dynamic>?;
                  if (data != null && data.containsKey('name')) {
                    String fullName = data['name'].toString();
                    if (fullName.isNotEmpty) {
                      displayName = fullName.split(' ')[0];
                    }
                  }
                }

                return Text(
                  "$displayName 👋",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    letterSpacing: 0.3,
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.receipt_long_rounded,
              color: Colors.white,
              size: 26,
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const OrdersScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primaryOrange,
                      isDark
                          ? const Color(0xFFFFB396)
                          : const Color(0xFFFF8C61),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: primaryOrange.withValues(alpha: 0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Hungry between classes?",
                      style: TextStyle(
                        color: isDark ? Colors.black : Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Skip the campus queues and order ahead!",
                      style: TextStyle(
                        color: isDark ? Colors.black87 : Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),

              Text(
                "Cuisine Categories",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),

              // 3. Dynamic Category List
              SizedBox(
                height: 42,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final bool isSelected =
                        _selectedCategory == category['name'];

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedCategory = category['name']!;
                        });
                      },
                      child: _buildCategoryChip(
                        context,
                        "${category['name']} ${category['emoji']}",
                        isSelected,
                        primaryOrange,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 25),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Available Campus Stalls",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: isDark
                          ? const Color(0x29FF9E79)
                          : const Color(0xFFFFF0E8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                    ),
                    icon: Icon(
                      Icons.map_rounded,
                      size: 16,
                      color: primaryOrange,
                    ),
                    label: Text(
                      "Map View",
                      style: TextStyle(
                        color: primaryOrange,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const MapScreen()),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 15),

              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('stalls')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                      child: CircularProgressIndicator(color: primaryOrange),
                    );
                  }
                  if (snapshot.hasError) {
                    return const Center(child: Text('Error loading stalls'));
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text('No stalls available right now.'),
                    );
                  }

                  // 4. FILTER THE STALLS BASED ON SELECTION
                  final allStalls = snapshot.data!.docs;
                  final filteredStalls = _selectedCategory == 'All'
                      ? allStalls
                      : allStalls.where((doc) {
                          var data = doc.data() as Map<String, dynamic>;
                          return data['category'] == _selectedCategory;
                        }).toList();

                  // 5. Handle empty state if a category has no stalls yet
                  if (filteredStalls.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          'No $_selectedCategory stalls found. 🧑‍🍳',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredStalls.length, // Use the filtered list
                    itemBuilder: (context, index) {
                      var stallData =
                          filteredStalls[index].data() as Map<String, dynamic>;
                      return _buildStallCard(
                        context,
                        filteredStalls[index].id,
                        stallData['name'] ?? 'Unknown Stall',
                        stallData['imageUrl'] ??
                            'https://via.placeholder.com/150',
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context,
    String label,
    bool isSelected,
    Color primaryOrange,
  ) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? primaryOrange : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: isSelected
              ? Colors.transparent
              : theme.colorScheme.onSurface.withValues(alpha: 0.1),
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: primaryOrange.withValues(alpha: 0.15),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.02),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Center(
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? (theme.brightness == Brightness.dark
                      ? Colors.black
                      : Colors.white)
                : theme.colorScheme.onSurface.withValues(alpha: 0.7),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildStallCard(
    BuildContext context,
    String docId,
    String name,
    String imageUrl,
  ) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              StallMenuScreen(stallId: docId, stallName: name),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        height: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 15,
              offset: const Offset(0, 6),
            ),
          ],
          image: DecorationImage(
            image: NetworkImage(imageUrl),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [
                Colors.black.withValues(alpha: 0.75),
                Colors.transparent,
              ],
            ),
          ),
          padding: const EdgeInsets.all(18),
          alignment: Alignment.bottomLeft,
          child: Text(
            name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ),
    );
  }
}
