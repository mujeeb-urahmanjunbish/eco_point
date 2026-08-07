import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_provider.dart';
import '../services/api_service.dart';
import '../models/reward.dart';
import '../utils/constants.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  List<Reward> _rewards = [];
  bool _loading = true;
  final List<String> _categories = ['Featured', 'Food', 'Campus', 'Discounts', 'Merch'];
  String _selectedCategory = 'Featured';

  @override
  void initState() {
    super.initState();
    _fetchRewards();
  }

  Future<void> _fetchRewards() async {
    try {
      final res = await ApiService().getRewards();
      if (res['success']) {
        final data = res['data'];
        final List<dynamic> list = data['rewards'] ?? [];
        setState(() {
          _rewards = list.map((e) => Reward.fromJson(e)).toList();
          _loading = false;
        });

        if (_rewards.isEmpty) {
          _loadMockRewards();
        }
      } else {
        setState(() => _loading = false);
        if (_rewards.isEmpty) _loadMockRewards();
      }
    } catch (e) {
      debugPrint('Error fetching rewards: $e');
      if (mounted) setState(() => _loading = false);
      if (_rewards.isEmpty) _loadMockRewards();
    }
  }

  void _loadMockRewards() {
    final mockData = [
      {'title': 'Free Campus Coffee', 'points': 300, 'image': 'assets/images/10% Cafe Discount.jpg', 'badge': 'Featured'},
      {'title': 'Printing Credits', 'points': 600, 'image': 'assets/images/Discount Voucher.jpg', 'badge': 'Campus'},
      {'title': 'Eco Tote Bag', 'points': 400, 'image': 'assets/images/Eco Tote Bag.jpg', 'badge': 'Merch'},
      {'title': 'Tree Planting', 'points': 1500, 'image': 'assets/images/Tree Planting.jpg', 'badge': 'Featured'},
      {'title': 'Reusable Bottle', 'points': 400, 'image': 'assets/images/Reusable Bottle.jpg', 'badge': 'Food'},
      {'title': 'Seed Pack', 'points': 150, 'image': 'assets/images/Seed Pack.jpg', 'badge': 'Campus'},
    ];
    setState(() {
      _rewards = mockData.map((e) => Reward.fromJson({
        '_id': 'mock_${e['title']}',
        'title': e['title'],
        'cost': e['points'],
        'image': e['image'],
        'description': 'Available for a limited time',
      })).toList();
    });
  }

  Future<void> _claim(Reward reward) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final currentPoints = auth.user?.points ?? 0;

    if (currentPoints < reward.cost) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not enough points.')));
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Redeem ${reward.title}?'),
        content: Text('This will cost ${reward.cost} EcoPoints.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Redeem', style: TextStyle(color: kPrimaryGreen))),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _loading = true);
    final res = await ApiService().claimReward(reward.id);
    if (!mounted) return;
    setState(() => _loading = false);

    if (res['success']) {
      auth.deductLocalPoints(reward.cost);
      auth.fetchProfile();
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Row(children: [Icon(Icons.check_circle, color: kPrimaryGreen), SizedBox(width: 8), Text('Reward redeemed successfully')]),
            content: Text('You have redeemed ${reward.title}. Your voucher will appear shortly.'),
            actions: [TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('OK', style: TextStyle(color: kPrimaryGreen)))],
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['error'] ?? 'Failed to redeem')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredRewards = _selectedCategory == 'Featured'
        ? _rewards
        : _rewards.where((reward) => reward.title.toLowerCase().contains(_selectedCategory.toLowerCase()) || _selectedCategory == 'Featured').toList();

    return Scaffold(
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator(color: kPrimaryGreen))
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Reward Marketplace', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Text('Spend EcoPoints on campus perks and exclusive rewards.', style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _categories.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          final selected = category == _selectedCategory;
                          return ChoiceChip(
                            label: Text(category),
                            selected: selected,
                            onSelected: (_) => setState(() => _selectedCategory = category),
                            selectedColor: kLightGreen,
                            labelStyle: TextStyle(color: selected ? kPrimaryGreen : Colors.black87, fontWeight: FontWeight.w600),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: filteredRewards.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.78,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemBuilder: (context, index) {
                        final item = filteredRewards[index];
                        return Container(
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    color: kLightGreen,
                                    alignment: Alignment.center,
                                    child: item.image != null && item.image!.startsWith('assets/')
                                        ? Image.asset(item.image!, fit: BoxFit.cover, width: double.infinity, height: double.infinity, errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported))
                                        : const Icon(Icons.card_giftcard_rounded, size: 48, color: kPrimaryGreen),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                              const SizedBox(height: 6),
                              Text(item.description ?? 'Limited-time reward', style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.eco_rounded, color: kPrimaryGreen, size: 16),
                                  const SizedBox(width: 4),
                                  Text('${item.cost} pts', style: const TextStyle(fontWeight: FontWeight.w700)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => _claim(item),
                                  child: const Text('Redeem'),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
