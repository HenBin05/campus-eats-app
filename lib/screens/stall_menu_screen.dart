import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'global_cart.dart';
import 'cart_screen.dart'; // We will create this file in Step 3!

class StallMenuScreen extends StatefulWidget {
  final String stallId;
  final String stallName;

  const StallMenuScreen({
    super.key,
    required this.stallId,
    required this.stallName,
  });

  @override
  State<StallMenuScreen> createState() => _StallMenuScreenState();
}

class _StallMenuScreenState extends State<StallMenuScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.stallName),
        backgroundColor: const Color(0xFFFF6B35),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CartScreen()),
              );
            },
          ),
        ],
      ),
      // Here is the StreamBuilder for the Menu!
      body: StreamBuilder<QuerySnapshot>(
        // THE MAGIC LINE: We use .where() to filter the menu by stallId
        stream: FirebaseFirestore.instance
            .collection('menu')
            .where('stallId', isEqualTo: widget.stallId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error loading menu.'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No menu items available for this stall yet.',
                style: TextStyle(color: Colors.grey),
              ),
            );
          }

          // Extract the filtered list of food items
          final menuItems = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: menuItems.length,
            itemBuilder: (context, index) {
              var food = menuItems[index].data() as Map<String, dynamic>;

              // Safely extract the data
              String foodName = food['name'] ?? 'Unknown Item';
              // Convert the number from Firebase into a double, default to 0.0 if missing
              double foodPrice = (food['price'] ?? 0.0).toDouble();
              String foodImage =
                  food['imageUrl'] ?? 'https://via.placeholder.com/80';

              return Card(
                margin: const EdgeInsets.only(bottom: 15),
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      // 1. Food Image
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          foodImage,
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.fastfood, size: 40),
                        ),
                      ),
                      const SizedBox(width: 15),

                      // 2. Food Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              foodName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              "RM ${foodPrice.toStringAsFixed(2)}",
                              style: const TextStyle(
                                color: Color(0xFFFF6B35),
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // 3. Add to Cart Button (The next phase!)
                      // 3. Add to Cart Button
                      IconButton(
                        icon: const Icon(
                          Icons.add_shopping_cart,
                          color: Color(0xFFFF6B35),
                        ),
                        onPressed: () {
                          // Add the selected food to our global cart list
                          myCart.add({
                            'name': foodName,
                            'price': foodPrice,
                            'stallId': widget.stallId,
                          });

                          // Show the popup message
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("$foodName added to cart!"),
                              duration: const Duration(seconds: 1),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
