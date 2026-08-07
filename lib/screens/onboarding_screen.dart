import 'package:flutter/material.dart';
import '../utils/constants.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class OnboardingPage {
  final String title;
  final String subtitle;
  final IconData icon;
  OnboardingPage(this.title, this.subtitle, this.icon);
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  final List<OnboardingPage> pages = [
    OnboardingPage('Earn points by recycling', 'Turn everyday waste into campus rewards and visible impact.', Icons.recycling_rounded),
    OnboardingPage('Scan in seconds', 'Quickly verify items and complete the drop-off flow with confidence.', Icons.qr_code_scanner_rounded),
    OnboardingPage('Redeem meaningful perks', 'Exchange EcoPoints for campus rewards, vouchers, and eco-friendly perks.', Icons.card_giftcard_rounded),
    OnboardingPage('Track your footprint', 'Watch your impact grow with clear progress and friendly challenges.', Icons.show_chart_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Image.asset(kLogoPath, width: 48, height: 48),
                  const Spacer(),
                  TextButton(onPressed: () => Navigator.of(context).pushReplacementNamed('/auth'), child: const Text('Skip')),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final p = pages[i];
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [kLightGreen, Colors.white], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 18, offset: const Offset(0, 10))],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
                            child: Icon(p.icon, size: 72, color: kPrimaryGreen),
                          ),
                          const SizedBox(height: 24),
                          Text(p.title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: kNavy)),
                          const SizedBox(height: 12),
                          Text(p.subtitle, textAlign: TextAlign.center, style: TextStyle(fontSize: 15, color: Colors.grey.shade700, height: 1.4)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18),
              child: Row(
                children: [
                  Row(
                    children: List.generate(pages.length, (i) {
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _index == i ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(color: _index == i ? kPrimaryGreen : kPrimaryGreen.withOpacity(0.3), borderRadius: BorderRadius.circular(12)),
                      );
                    }),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: () {
                      if (_index < pages.length - 1) {
                        _controller.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeInOut);
                      } else {
                        Navigator.of(context).pushReplacementNamed('/auth');
                      }
                    },
                    child: Text(_index == pages.length - 1 ? 'Get Started' : 'Next'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
