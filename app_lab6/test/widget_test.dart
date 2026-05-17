import 'package:app_lab6/screens/user_management_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders user management form', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: UserManagementPage(autoLoad: false)),
    );

    expect(find.text('Lab 6 - User API'), findsWidgets);
    expect(find.text('Create user'), findsOneWidget);
    expect(find.byIcon(Icons.person), findsOneWidget);
    expect(find.byIcon(Icons.admin_panel_settings), findsOneWidget);
  });
}
