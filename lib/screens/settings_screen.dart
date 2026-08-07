import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        foregroundColor: Colors.black,
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Notification Settings'),
            value: true,
            onChanged: (val) {},
          ),
          const ListTile(
            leading: Icon(Icons.privacy_tip),
            title: Text('Privacy'),
            trailing: Icon(Icons.arrow_forward_ios),
          ),
          SwitchListTile(
            title: const Text('Theme (Light/Dark)'),
            secondary: const Icon(Icons.brightness_6),
            value: false,
            onChanged: (val) {},
          ),
        ],
      ),
    );
  }
}
