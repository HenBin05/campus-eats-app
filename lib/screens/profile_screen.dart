import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/custom_nav.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color orange = Color(0xFFFF6633);
  String get _userId => FirebaseAuth.instance.currentUser!.uid;

  String name = 'Alex Johnson';
  String email = 'alexjohnson@gmail.com';
  String phone = '+ (60) 12-345-6789';
  String address = '123, Jalan Sunsuria, 43900 Sepang Selangor';
  bool _loading = true;

  final _db = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _readProfile();
  }

  Future<void> _readProfile() async {
    try {
      final doc = await _db
          .collection('users')
          .doc(_userId)
          .get()
          .timeout(const Duration(seconds: 5));
      if (doc.exists) {
        final d = doc.data()!;
        setState(() {
          name = d['name'] ?? name;
          email = d['email'] ?? email;
          phone = d['phone'] ?? phone;
          address = d['address'] ?? address;
        });
      }
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveProfile(String n, String e, String p, String a) async {
    await _db.collection('users').doc(_userId).set({
      'name': n,
      'email': e,
      'phone': p,
      'address': a,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    setState(() {
      name = n;
      email = e;
      phone = p;
      address = a;
    });
  }

  Future<void> _deleteProfile() async {
    await _db.collection('users').doc(_userId).delete();
    setState(() {
      name = 'Alex Johnson';
      email = 'alexjohnson@gmail.com';
      phone = '+ (60) 12-345-6789';
      address = '123, Jalan Sunsuria';
    });
  }

  void _showEditDialog() {
    final nc = TextEditingController(text: name);
    final ec = TextEditingController(text: email);
    final pc = TextEditingController(text: phone);
    final ac = TextEditingController(text: address);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(nc, 'Name', Icons.person_outline),
              const SizedBox(height: 12),
              _field(ec, 'E-mail', Icons.mail_outline),
              const SizedBox(height: 12),
              _field(pc, 'Phone Number', Icons.phone_outlined),
              const SizedBox(height: 12),
              _field(ac, 'Address', Icons.home_outlined),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteProfile();
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
          ElevatedButton(
            onPressed: () async {
              await _saveProfile(nc.text, ec.text, pc.text, ac.text);
              if (mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, String label, IconData icon) {
    return TextField(
      controller: c,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: orange, size: 20),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: orange),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading)
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: orange)),
      );
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      bottomNavigationBar: const CustomBottomNav(activeIndex: 3),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                children: [
                  const Icon(Icons.arrow_back, size: 22, color: Colors.black),
                  const SizedBox(width: 10),
                  const Text(
                    'Profile',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  const Icon(
                    Icons.settings_outlined,
                    size: 24,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: const Color(0xFFD6E4F7),
                  child: ClipOval(
                    child: Image.network(
                      'https://cdn-icons-png.flaticon.com/512/3135/3135715.png',
                      width: 76,
                      height: 76,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.person,
                        size: 44,
                        color: Color(0xFF5B8DB8),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: orange, width: 1.5),
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      size: 13,
                      color: orange,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              name,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _showEditDialog,
              icon: const Icon(Icons.edit, size: 13, color: Colors.white),
              label: const Text(
                'Edit Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: orange,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 36,
                  vertical: 10,
                ),
                elevation: 0,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  const _StatItem(
                    icon: Icons.confirmation_number_outlined,
                    value: '7',
                    label: 'Vouchers',
                  ),
                  _VDiv(),
                  const _StatItem(
                    icon: Icons.receipt_long_outlined,
                    value: '21',
                    label: 'Orders',
                  ),
                  _VDiv(),
                  const _StatItem(
                    icon: Icons.favorite_border,
                    value: '5',
                    label: 'Favourites',
                  ),
                  _VDiv(),
                  const _StatItem(
                    icon: Icons.star_border,
                    value: '100',
                    label: 'Points',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  _InfoRow(
                    icon: Icons.person_outline,
                    title: 'Name',
                    value: name,
                  ),
                  const Divider(height: 1, indent: 62),
                  _InfoRow(
                    icon: Icons.mail_outline,
                    title: 'E-mail',
                    value: email,
                  ),
                  const Divider(height: 1, indent: 62),
                  _InfoRow(
                    icon: Icons.phone_outlined,
                    title: 'Phone Number',
                    value: phone,
                  ),
                  const Divider(height: 1, indent: 62),
                  _InfoRow(
                    icon: Icons.home_outlined,
                    title: 'Address',
                    value: address,
                  ),
                ],
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String value, label;
  const _StatItem({
    required this.icon,
    required this.value,
    required this.label,
  });
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: const Color(0xFFFF6633), size: 22),
      const SizedBox(height: 2),
      Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
          color: Colors.black,
        ),
      ),
      Text(label, style: const TextStyle(fontSize: 11, color: Colors.black54)),
    ],
  );
}

class _VDiv extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(height: 40, width: 1, color: Colors.grey[200]);
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title, value;
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    child: Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: Color(0xFFFF6633),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white, size: 17),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.black,
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontSize: 11, color: Colors.black54),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
