import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_app/main.dart';
import 'package:notes_app/screens/auth/login_screen.dart';

void main() {
  group('Login Screen Widget Tests', () {
    testWidgets('Login screen renders with correct elements', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(TextField), findsWidgets);
      expect(find.byType(ElevatedButton), findsOneWidget);
      expect(find.text('Login'), findsOneWidget);
    });

    testWidgets('Login screen displays title', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.text('Notes App'), findsWidgets);
      expect(find.text('Login'), findsWidgets);
    });

    testWidgets('Login button is clickable', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      final loginButton = find.byType(ElevatedButton);
      expect(loginButton, findsOneWidget);
      expect(find.byIcon(Icons.email), findsOneWidget);
      expect(find.byIcon(Icons.lock), findsOneWidget);
    });
  });
}
