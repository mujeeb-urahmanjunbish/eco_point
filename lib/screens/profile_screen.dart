import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../utils/constants.dart';
import 'settings_screen.dart';
import 'help_faq_screen.dart';
import 'debug_override_screen.dart';

class ProfileScreen extends StatelessWidget {
  final badges = [
    {'title': 'First Recycling', 'desc': 'Completed your first drop-off'},
    {'title': 'Weekly Champion', 'desc': '7-day streak unlocked'},
    {'title': 'Top Recycler', 'desc': 'Top 10 campus recyclers'},
  ];

  ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;
    final points = user?.points ?? 0;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Profile', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text('Track your progress and personal impact.', style: TextStyle(color: Colors.grey.shade600)),
                      ],
                    ),
                  ),
                  if (kDebugMode)
                    IconButton(
                      icon: const Icon(Icons.developer_mode_rounded),
                      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const DebugOverrideScreen())),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [kPrimaryGreen, const Color(0xFF69C085)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  children: [
                    CircleAvatar(radius: 34, backgroundColor: Colors.white, child: ClipOval(child: Image.asset(kLogoPath, fit: BoxFit.cover, width: 64, height: 64))),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user?.username ?? 'Eco Student', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                          const SizedBox(height: 4),
                          Text(user?.email ?? 'student@campus.edu', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12)),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(Icons.eco_rounded, color: Colors.white, size: 16),
                              const SizedBox(width: 6),
                              Text('$points EcoPoints', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _metricCard('Level', 'Green Champion', Icons.emoji_events_rounded)),
                  const SizedBox(width: 10),
                  Expanded(child: _metricCard('Streak', '7 days', Icons.local_fire_department_rounded)),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Badges', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: badges.map((badge) {
                  final title = badge['title']!;
                  final desc = badge['desc']!;
                  return Container(
                    width: (MediaQuery.of(context).size.width - 60) / 2,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.emoji_events_rounded, color: kAccentYellow),
                        const SizedBox(height: 8),
                        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(desc, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                      ],
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              _settingsTile(context, Icons.settings_rounded, 'Settings', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
              _settingsTile(context, Icons.notifications_rounded, 'Notifications', () {}),
              _settingsTile(context, Icons.help_outline_rounded, 'Help & FAQ', () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpFaqScreen()))),
              _settingsTile(context, Icons.logout_rounded, 'Logout', () => Provider.of<AuthProvider>(context, listen: false).logout()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricCard(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(14)), child: Icon(icon, color: kPrimaryGreen)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _settingsTile(BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Icon(icon, color: kPrimaryGreen),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
      ),
    );
  }
}
