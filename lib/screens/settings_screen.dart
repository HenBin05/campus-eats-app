import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/custom_nav.dart';
import 'support_screen.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  static const Color orange = Color(0xFFFF6633);
  String get _userId => FirebaseAuth.instance.currentUser!.uid;

  bool _notifications = true;
  bool _locationServices = true;
  bool _loading = true;

  final _db = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _readSettings();
  }

  Future<void> _readSettings() async {
    try {
      final doc = await _db
          .collection('settings')
          .doc(_userId)
          .get()
          .timeout(const Duration(seconds: 5));
      if (doc.exists) {
        final d = doc.data()!;
        setState(() {
          _notifications = d['notifications'] ?? true;
          _locationServices = d['locationServices'] ?? true;
        });
      }
    } catch (_) {
      // Silently fall back to defaults if error
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    await _db.collection('settings').doc(_userId).set({
      'notifications': _notifications,
      'locationServices': _locationServices,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> _resetSettings() async {
    await _db.collection('settings').doc(_userId).delete();
    setState(() {
      _notifications = true;
      _locationServices = true;
    });
  }

  void _onToggle(String key, bool value) {
    setState(() {
      if (key == 'notifications') _notifications = value;
      if (key == 'locationServices') _locationServices = value;
    });
    _saveSettings();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading)
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: orange)),
      );

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F2),
      bottomNavigationBar: const CustomBottomNav(activeIndex: 4),
      body: SafeArea(
        child: Column(
          children: [
            // --- APP BAR ---
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  const Icon(Icons.arrow_back, size: 22, color: Colors.black),
                  const SizedBox(width: 12),
                  const Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const Spacer(),
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert, color: Colors.black),
                    onSelected: (v) {
                      if (v == 'reset') _resetSettings();
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                        value: 'reset',
                        child: Text('Reset to Defaults'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- PREFERENCES ---
                    const _SectionHeader('PREFERENCES'),
                    const SizedBox(height: 8),
                    _Card(
                      children: [
                        _ToggleRow(
                          icon: Icons.notifications_outlined,
                          label: 'Notifications',
                          value: _notifications,
                          onChanged: (v) => _onToggle('notifications', v),
                        ),
                        _HDivider(),
                        const _ArrowRow(
                          icon: Icons.language,
                          label: 'Languages',
                          trailing: 'English',
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // --- PRIVACY & SECURITY ---
                    const _SectionHeader('PRIVACY & SECURITY'),
                    const SizedBox(height: 8),
                    _Card(
                      children: [
                        const _ArrowRow(
                          icon: Icons.security_outlined,
                          label: 'App Permissions',
                        ),
                        _HDivider(),
                        const _ArrowRow(
                          icon: Icons.vpn_key_outlined,
                          label: 'Change Password',
                        ),
                        _HDivider(),
                        _ToggleRow(
                          icon: Icons.location_on_outlined,
                          label: 'Location Services',
                          value: _locationServices,
                          onChanged: (v) => _onToggle('locationServices', v),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // --- ABOUT ---
                    const _SectionHeader('ABOUT'), const SizedBox(height: 8),
                    _Card(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SupportScreen(),
                            ),
                          ),
                          child: const _ArrowRow(
                            icon: Icons.article_outlined,
                            label: 'Support / FAQ',
                          ),
                        ),
                        _HDivider(),
                        const _ArrowRow(
                          icon: Icons.policy_outlined,
                          label: 'Privacy Policy',
                        ),
                        _HDivider(),
                        const _ArrowRow(
                          icon: Icons.info_outline,
                          label: 'App Version',
                          trailing: 'v1.2.0',
                          showChevron: false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // --- LOG OUT BUTTON ---
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          if (mounted) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LoginPage(),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.logout, color: orange, size: 20),
                        label: const Text(
                          'LOG OUT',
                          style: TextStyle(
                            color: orange,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFE0CC),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 0,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- HELPER WIDGETS ---
class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: Colors.grey[500],
      letterSpacing: 0.8,
    ),
  );
}

class _Card extends StatelessWidget {
  final List<Widget> children;
  const _Card({required this.children});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Column(children: children),
  );
}

class _HDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 56, endIndent: 16);
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    child: Row(
      children: [
        Icon(icon, color: const Color(0xFFFF6633), size: 22),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: Colors.white,
          activeTrackColor: const Color(0xFFFF6633),
          inactiveThumbColor: Colors.white,
          inactiveTrackColor: Colors.grey[300],
        ),
      ],
    ),
  );
}

class _ArrowRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String? trailing;
  final bool showChevron;
  const _ArrowRow({
    required this.icon,
    required this.label,
    this.trailing,
    this.showChevron = true,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Row(
      children: [
        Icon(icon, color: const Color(0xFFFF6633), size: 22),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: TextStyle(fontSize: 13, color: Colors.grey[400]),
          ),
        if (showChevron) ...[
          const SizedBox(width: 4),
          Icon(Icons.chevron_right, size: 20, color: Colors.grey[400]),
        ],
      ],
    ),
  );
}
