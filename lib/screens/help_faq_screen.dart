import 'package:flutter/material.dart';

class HelpFaqScreen extends StatelessWidget {
  const HelpFaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & FAQ'),
        foregroundColor: Colors.black,
      ),
      body: ListView(
        children: const [
          ExpansionTile(
            title: Text('How EcoPoints works'),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Earn points by recycling items and redeem them for rewards.'),
              ),
            ],
          ),
          ExpansionTile(
            title: Text('How to scan items'),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Use the scan button to scan the QR code on the recycling machine.'),
              ),
            ],
          ),
          ExpansionTile(
            title: Text('How rewards are redeemed'),
            children: [
              Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Go to the rewards tab and select a reward to redeem with your points.'),
              ),
            ],
          ),
          ListTile(
            title: Text('Contact support'),
            subtitle: Text('support@ecopoints.com'),
            leading: Icon(Icons.email),
          ),
        ],
      ),
    );
  }
}
