import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:audioplayers/audioplayers.dart';
import '../widgets/custom_nav.dart';
import '../theme_notifier.dart';
import 'support_screen.dart';
import 'login_screen.dart';
import 'change_password_screen.dart';
import 'global_cart.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String get _userId => FirebaseAuth.instance.currentUser!.uid;
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _notifications = true;
  bool _locationServices = true;
  String _notificationSound = 'audio/ding.mp3';
  bool _loading = true;

  final _db = FirebaseFirestore.instance;

  final List<Map<String, String>> _audioOptions = [
    {'name': 'Default Ding', 'path': 'audio/chime.mp3'},
    {'name': 'Bell', 'path': 'audio/bells.wav'},
    {'name': 'Chinese', 'path': 'audio/chinese.mp3'},
    {'name': 'Sparkle', 'path': 'audio/sparkle.wav'},
  ];

  @override
  void initState() {
    super.initState();
    _readSettings();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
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
          _notificationSound = d['notificationSound'] ?? 'audio/ding.mp3';
        });
      }
    } catch (_) {
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveSettings() async {
    await _db.collection('settings').doc(_userId).set({
      'notifications': _notifications,
      'locationServices': _locationServices,
      'notificationSound': _notificationSound,
      'isDarkMode': ThemeNotifier.isDarkMode.value,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  void _onToggle(String key, bool value) {
    setState(() {
      if (key == 'notifications') _notifications = value;
      if (key == 'locationServices') _locationServices = value;
    });
    _saveSettings();
  }

  String _getSoundName() {
    final option = _audioOptions.firstWhere(
      (o) => o['path'] == _notificationSound,
      orElse: () => _audioOptions[0],
    );
    return option['name']!;
  }

  void _showSoundPicker(
    BuildContext context,
    Color primaryOrange,
    ThemeData theme,
  ) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: theme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            "Alert Sound",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _audioOptions.map((option) {
              bool isSelected = _notificationSound == option['path'];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  option['name']!,
                  style: TextStyle(
                    color: isSelected
                        ? primaryOrange
                        : theme.colorScheme.onSurface,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                trailing: isSelected
                    ? Icon(Icons.check_circle_rounded, color: primaryOrange)
                    : const Icon(Icons.circle_outlined, color: Colors.grey),
                onTap: () {
                  _audioPlayer.play(AssetSource(option['path']!));
                  setState(() {
                    _notificationSound = option['path']!;
                  });
                  _saveSettings();
                  Navigator.pop(context);
                },
              );
            }).toList(),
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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      bottomNavigationBar: const CustomBottomNav(activeIndex: 4),
      appBar: AppBar(
        title: const Text(
          "Settings",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: primaryOrange,
        foregroundColor: isDark ? Colors.black : Colors.white,
        elevation: 0,
      ),
      body: _loading
          ? Center(child: CircularProgressIndicator(color: primaryOrange))
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "APP PREFERENCES",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSettingsGroup(
                    context,
                    children: [
                      _ToggleRow(
                        icon: Icons.notifications_active_outlined,
                        label: 'Push Notifications',
                        value: _notifications,
                        onChanged: (v) => _onToggle('notifications', v),
                        orange: primaryOrange,
                      ),
                      const Divider(height: 1, indent: 50, color: Colors.grey),

                      // NEW GLOBAL SOUND SETTING
                      _ArrowRow(
                        icon: Icons.music_note_rounded,
                        label: 'Alert Sound',
                        trailing: _getSoundName(),
                        orange: primaryOrange,
                        onTap: () =>
                            _showSoundPicker(context, primaryOrange, theme),
                      ),
                      const Divider(height: 1, indent: 50, color: Colors.grey),

                      ValueListenableBuilder<bool>(
                        valueListenable: ThemeNotifier.isDarkMode,
                        builder: (context, isDarkTheme, child) {
                          return _ToggleRow(
                            icon: isDarkTheme
                                ? Icons.dark_mode_rounded
                                : Icons.dark_mode_outlined,
                            label: 'Dark Mode',
                            value: isDarkTheme,
                            onChanged: (value) {
                              ThemeNotifier.toggleTheme(value);
                              _saveSettings();
                            },
                            orange: primaryOrange,
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 50, color: Colors.grey),

                      _ToggleRow(
                        icon: Icons.location_on_outlined,
                        label: 'Location Services',
                        value: _locationServices,
                        onChanged: (v) => _onToggle('locationServices', v),
                        orange: primaryOrange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),

                  const Text(
                    "SECURITY",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSettingsGroup(
                    context,
                    children: [
                      _ArrowRow(
                        icon: Icons.lock_outline_rounded,
                        label: 'Change Password',
                        orange: primaryOrange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const ChangePasswordScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 50, color: Colors.grey),
                      _ArrowRow(
                        icon: Icons.security_rounded,
                        label: 'App Permissions',
                        orange: primaryOrange,
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),

                  const Text(
                    "ABOUT",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _buildSettingsGroup(
                    context,
                    children: [
                      _ArrowRow(
                        icon: Icons.help_outline_rounded,
                        label: 'Support & FAQ',
                        orange: primaryOrange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SupportScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(height: 1, indent: 50, color: Colors.grey),
                      _ArrowRow(
                        icon: Icons.info_outline_rounded,
                        label: 'App Version',
                        orange: primaryOrange,
                        trailing: 'v1.0.0',
                        showChevron: false,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: const BorderSide(
                          color: Colors.redAccent,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: () async {
                        myCart.clear();
                        await FirebaseAuth.instance.signOut();
                        ThemeNotifier.toggleTheme(false);

                        if (context.mounted) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LoginPage(),
                            ),
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Colors.redAccent,
                      ),
                      label: const Text(
                        "Log Out",
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildSettingsGroup(
    BuildContext context, {
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final Color orange;

  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
    required this.orange,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: orange, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: const Color(0xFF2EBA6C),
          ),
        ],
      ),
    );
  }
}

class _ArrowRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color orange;
  final String? trailing;
  final bool showChevron;
  final VoidCallback? onTap;

  const _ArrowRow({
    required this.icon,
    required this.label,
    required this.orange,
    this.trailing,
    this.showChevron = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Row(
          children: [
            Icon(icon, color: orange, size: 24),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing!,
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            if (showChevron)
              const Icon(Icons.chevron_right_rounded, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
