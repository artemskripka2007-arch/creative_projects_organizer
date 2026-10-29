import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:creative_projects_organizer/main.dart';
import 'package:creative_projects_organizer/screens/home_screen.dart';

void main() {
  // ТЕСТ 1. Перевірка екрана авторизації
  testWidgets('Creative Space відкриває екран авторизації', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CreativeSpaceApp());

    expect(find.text('Creative Space'), findsOneWidget);
    expect(find.text('Вітаємо знову!'), findsOneWidget);
    expect(find.text('Увійти'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });

  // ТЕСТ 2. Перехід до реєстрації
  testWidgets('Перехід із входу до реєстрації', (WidgetTester tester) async {
    await tester.pumpWidget(const CreativeSpaceApp());

    final registerButton = find.text('Зареєструватися');

    await tester.ensureVisible(registerButton);
    await tester.pumpAndSettle();

    await tester.tap(registerButton);
    await tester.pumpAndSettle();

    expect(find.text('Створити акаунт'), findsOneWidget);
    expect(find.text('Підтвердіть пароль'), findsOneWidget);
  });

  // ТЕСТ 3. Перехід на головний екран
  testWidgets('Перехід із входу на головний екран', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CreativeSpaceApp());

    final loginButton = find.text('Увійти');

    await tester.ensureVisible(loginButton);
    await tester.pumpAndSettle();

    await tester.tap(loginButton);
    await tester.pumpAndSettle();

    // Перевірка відкриття головного екрана
    expect(find.byType(HomeScreen), findsOneWidget);

    // Перевірка нижньої навігації
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
