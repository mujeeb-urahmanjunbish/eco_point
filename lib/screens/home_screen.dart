import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.isAuthenticated) {
        auth.fetchProfile();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;
    final totalPoints = user?.points ?? 0;

    final level = (totalPoints / 1000).floor() + 1;
    final nextLevelPoints = level * 1000;
    final progress = (totalPoints % 1000) / 1000.0;
    final userName = (user?.username ?? 'friend').split(' ').first;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => auth.fetchProfile(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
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
                          Text('Hello, $userName 🌱', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 4),
                          Text('Your campus recycling journey is looking strong.', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pushNamed('/profile'),
                      child: CircleAvatar(
                        radius: 24,
                        backgroundColor: kLightGreen,
                        child: ClipOval(child: Image.asset(kLogoPath, fit: BoxFit.cover, width: 44, height: 44)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [kPrimaryGreen, const Color(0xFF4CBF77)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [BoxShadow(color: kPrimaryGreen.withOpacity(0.18), blurRadius: 18, offset: const Offset(0, 10))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.eco_rounded, color: Colors.white, size: 22),
                          const SizedBox(width: 8),
                          const Text('YOUR ECOPOINTS', style: TextStyle(color: Colors.white70, fontSize: 12, letterSpacing: 1.2)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('$totalPoints', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Colors.white)),
                      const SizedBox(height: 8),
                      Text('48 items recycled • 4.2 kg plastic diverted', style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 13)),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          const Icon(Icons.emoji_events_outlined, color: Colors.white70, size: 18),
                          const SizedBox(width: 6),
                          Text('Level: ${_labelForLevel(level)}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _actionCard(context, Icons.qr_code_scanner_rounded, 'Scan Item', 'Log a recyclable', () => Navigator.of(context).pushNamed('/scan')),
                    _actionCard(context, Icons.location_on_rounded, 'Smart Bins', 'Find nearby bins', () => Navigator.of(context).pushNamed('/map')),
                    _actionCard(context, Icons.trending_up_rounded, 'Impact', 'See your impact', () => Navigator.of(context).pushNamed('/history')),
                    _actionCard(context, Icons.card_giftcard_rounded, 'Rewards', 'Redeem points', () => Navigator.of(context).pushNamed('/rewards')),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Active Challenges', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    TextButton(onPressed: () => Navigator.of(context).pushNamed('/history'), child: const Text('View all')),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 178,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _challengeCard('Plastic-Free Week', 'Recycle 10 plastic items this week', '+200', '5 days left', 0.72),
                      _challengeCard('E-Waste Hero', 'Recycle 1 electronic item', '+150', '10 days left', 0.45),
                      _challengeCard('Campus Recycling', 'Recycle 20 items this month', '+500', '12 days left', 0.33),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Reward Marketplace', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    TextButton(onPressed: () => Navigator.of(context).pushNamed('/rewards'), child: const Text('Open')),
                  ],
                ),
                const SizedBox(height: 10),
                _rewardPreview(context),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed('/scan'),
        backgroundColor: kPrimaryGreen,
        icon: const Icon(Icons.qr_code_scanner_rounded),
        label: const Text('Scan Item'),
      ),
    );
  }

  Widget _actionCard(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 56) / 2,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(14)),
                  child: Icon(icon, color: kPrimaryGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                      const SizedBox(height: 4),
                      Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _challengeCard(String title, String description, String reward, String daysLeft, double progress) {
    return Container(
      width: 240,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.emoji_events_outlined, color: kPrimaryGreen, size: 18),
              ),
              const Spacer(),
              Text(reward, style: const TextStyle(fontWeight: FontWeight.w700, color: kPrimaryGreen)),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(description, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          const Spacer(),
          LinearProgressIndicator(value: progress, minHeight: 8, backgroundColor: kLightGreen, color: kPrimaryGreen),
          const SizedBox(height: 8),
          Text(daysLeft, style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _rewardPreview(BuildContext context) {
    final rewards = [
      {'title': 'Campus Coffee', 'points': '300', 'icon': Icons.local_cafe_rounded},
      {'title': 'Printing Credits', 'points': '600', 'icon': Icons.print_rounded},
    ];

    return Column(
      children: rewards.map((reward) {
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: kLightGreen, borderRadius: BorderRadius.circular(14)),
                child: Icon(reward['icon'] as IconData, color: kPrimaryGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(reward['title'] as String, style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text('Limited-time reward • ${reward['points']} EcoPoints', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pushNamed('/rewards'),
                style: ElevatedButton.styleFrom(minimumSize: const Size(0, 40), padding: const EdgeInsets.symmetric(horizontal: 12)),
                child: const Text('Redeem'),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _labelForLevel(int level) {
    if (level >= 4) return 'Sustainability Hero';
    if (level == 3) return 'Green Champion';
    if (level == 2) return 'Eco Explorer';
    return 'Eco Starter';
  }
}
