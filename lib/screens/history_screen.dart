import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/transaction.dart';
import '../utils/constants.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Transaction> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchHistory();
  }

  Future<void> _fetchHistory() async {
    List<Transaction> history = [];

    try {
      final res = await ApiService().getHistory().timeout(const Duration(seconds: 8));
      if (res['success'] && res['data'] is List) {
        final List<dynamic> list = res['data'];
        history = list.map((e) => Transaction.fromJson(e)).toList();
        history.sort((a, b) => b.timestamp.compareTo(a.timestamp));
      }
    } on TimeoutException {
    } catch (_) {}

    if (!mounted) return;
    setState(() {
      _history = history;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final weeklyData = List.generate(7, (i) => Random().nextInt(40) + 10);

    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kPrimaryGreen))
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                child: Column(
                  children: [
                    Row(children: [const Expanded(child: Text('Impact & history', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800))), Icon(Icons.insights_rounded, color: kPrimaryGreen)]),
                    const SizedBox(height: 6),
                    Text('Your recycling milestones, verified transactions, and recent activity.', style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Weekly activity', style: TextStyle(fontWeight: FontWeight.w700)),
                        SizedBox(height: 180, child: Padding(padding: const EdgeInsets.only(top: 12), child: _buildBarChart(weeklyData))),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: _history.isEmpty
                          ? const Center(child: Text('No recycling activity yet'))
                          : ListView.builder(
                              itemCount: _history.length,
                              itemBuilder: (context, i) {
                                final h = _history[i];
                                final isEarn = h.type == 'EARN';
                                return Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                                  child: Row(
                                    children: [
                                      CircleAvatar(backgroundColor: isEarn ? kLightGreen : Colors.orange[100], child: Icon(isEarn ? Icons.recycling_rounded : Icons.shopping_bag_rounded, color: isEarn ? kPrimaryGreen : Colors.orange)),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                          Text(h.description.isNotEmpty ? h.description : (isEarn ? 'Recycled Item' : 'Redeemed Reward'), style: const TextStyle(fontWeight: FontWeight.w700)),
                                          const SizedBox(height: 4),
                                          Text(DateFormat('MMM dd, yyyy HH:mm').format(h.timestamp.toLocal()), style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                          if (h.verified)
                                            const Row(children: [Icon(Icons.verified_rounded, size: 14, color: kPrimaryGreen), SizedBox(width: 4), Text('Blockchain Verified', style: TextStyle(fontSize: 10, color: kPrimaryGreen))])
                                          else if (h.txHash != null)
                                            const Row(children: [Icon(Icons.hourglass_empty_rounded, size: 14, color: Colors.grey), SizedBox(width: 4), Text('Verification Pending', style: TextStyle(fontSize: 10, color: Colors.grey))]),
                                        ]),
                                      ),
                                      Text('${isEarn ? '+' : '-'}${h.amount}', style: TextStyle(fontWeight: FontWeight.w700, color: isEarn ? kPrimaryGreen : Colors.red)),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildBarChart(List<int> values) {
    final maxY = (values.reduce(max) + 10).toDouble();
    return BarChart(
      BarChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 24, getTitlesWidget: (val, meta) { final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']; return SideTitleWidget(axisSide: meta.axisSide, child: Text(days[val.toInt() % 7], style: const TextStyle(fontSize: 10))); }, interval: 1)),
        ),
        barGroups: List.generate(values.length, (i) => BarChartGroupData(x: i, barRods: [BarChartRodData(toY: values[i].toDouble(), width: 16, borderRadius: BorderRadius.circular(6), color: kPrimaryGreen)])),
        maxY: maxY,
      ),
    );
  }
}
