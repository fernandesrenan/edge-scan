import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:edgescan/main.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const EdgeScanApp());
    await tester.pump();

    expect(find.byType(Scaffold), findsWidgets);
  });
}
