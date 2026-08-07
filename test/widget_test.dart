import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:ecopoints_ui/screens/home_screen.dart';
import 'package:ecopoints_ui/services/auth_provider.dart';

void main() {
  testWidgets('home screen shows a personalized greeting', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => AuthProvider(),
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    expect(find.textContaining('Hello'), findsOneWidget);
  });
}
