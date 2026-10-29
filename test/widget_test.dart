
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:creative_projects_organizer/main.dart';

void main() {
  testWidgets('На головному екрані є назва і тематичні блоки', (tester) async {
    await tester.pumpWidget(const CreativeOrganizerApp());

    expect(find.text('Creative Space'), findsOneWidget);
    expect(find.text('Твори у своєму\nритмі.'), findsOneWidget);
    expect(find.text('Етапи роботи'), findsOneWidget);
    expect(find.text('Матеріали'), findsOneWidget);
    expect(find.text('Строки виконання'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });
}
