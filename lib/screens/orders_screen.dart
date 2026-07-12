import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:audioplayers/audioplayers.dart';
import '../widgets/custom_nav.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final Set<String> _notifiedOrders = {};
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _audioPlayer.setReleaseMode(ReleaseMode.release);
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _triggerOrderReadyAlert(
    BuildContext context,
    String orderId,
    String orderDetails,
    ThemeData theme,
    Color accentGreen,
    Color primaryOrange,
  ) async {
    String soundPath = 'audio/ding.mp3';

    try {
      String uid = FirebaseAuth.instance.currentUser!.uid;
      DocumentSnapshot settingsDoc = await FirebaseFirestore.instance
          .collection('settings')
          .doc(uid)
          .get();

      if (settingsDoc.exists &&
          settingsDoc.data().toString().contains('notificationSound')) {
        soundPath = settingsDoc.get('notificationSound');
      }
    } catch (e) {
      debugPrint("Could not fetch global sound: $e");
    }

    _audioPlayer.play(AssetSource(soundPath));

    if (!context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          contentPadding: const EdgeInsets.all(24),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: accentGreen.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.celebration_rounded,
                  color: accentGreen,
                  size: 42,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                "Order is Ready! 🎉",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Your fresh order of [$orderDetails] is ready for pickup!",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryOrange,
                    foregroundColor: theme.brightness == Brightness.dark
                        ? Colors.black
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    Navigator.pop(context);
                    await FirebaseFirestore.instance
                        .collection('orders')
                        .doc(orderId)
                        .update({'status': 'Collected'});
                  },
                  child: const Text(
                    "Collect Food",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color primaryOrange = isDark
        ? const Color(0xFFFF9E79)
        : const Color(0xFFFF6B35);
    const Color accentGreen = Color(0xFF2EBA6C);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: const CustomBottomNav(activeIndex: 1),
      appBar: AppBar(
        title: const Text(
          "My Orders",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryOrange,
        foregroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // FIXED: Explicitly filter by the current logged-in user's UID
        stream: FirebaseFirestore.instance
            .collection('orders')
            .where('userId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: primaryOrange),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "You have no active orders yet. 🍩",
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            );
          }

          // FIXED: Sort documents locally by timestamp (newest first) to prevent index requirements
          final orders = snapshot.data!.docs.toList();
          orders.sort((a, b) {
            var dataA = a.data() as Map<String, dynamic>;
            var dataB = b.data() as Map<String, dynamic>;
            Timestamp timeA = dataA['timestamp'] ?? Timestamp.now();
            Timestamp timeB = dataB['timestamp'] ?? Timestamp.now();
            return timeB.compareTo(timeA);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const BouncingScrollPhysics(),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              var orderData = orders[index].data() as Map<String, dynamic>;
              String orderId = orders[index].id;

              double totalAmount = (orderData['totalAmount'] ?? 0.0).toDouble();
              String status = orderData['status'] ?? 'Preparing';
              List<dynamic> itemsList = orderData['items'] ?? [];
              String orderSummary = itemsList
                  .map((item) => item['name'])
                  .join(", ");

              String orderStallId = 'unknown';
              if (itemsList.isNotEmpty &&
                  itemsList.first.containsKey('stallId')) {
                orderStallId = itemsList.first['stallId'].toString();
              }

              bool isPreparing = status == 'Preparing';

              if (status == 'Completed' && !_notifiedOrders.contains(orderId)) {
                _notifiedOrders.add(orderId);
                Future.microtask(
                  () => _triggerOrderReadyAlert(
                    context,
                    orderId,
                    orderSummary,
                    theme,
                    accentGreen,
                    primaryOrange,
                  ),
                );
              }

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                isPreparing
                                    ? Icons.cookie_outlined
                                    : Icons.check_circle_outline_rounded,
                                color: isPreparing
                                    ? primaryOrange
                                    : accentGreen,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Order Summary",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: theme.colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: isPreparing
                                  ? primaryOrange.withValues(alpha: 0.15)
                                  : accentGreen.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: isPreparing
                                    ? primaryOrange
                                    : accentGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Divider(color: Colors.grey, height: 1),
                      ),
                      Text(
                        orderSummary,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Total: RM ${totalAmount.toStringAsFixed(2)}",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Colors.redAccent,
                              size: 22,
                            ),
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection('orders')
                                  .doc(orderId)
                                  .delete();
                            },
                          ),
                        ],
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
