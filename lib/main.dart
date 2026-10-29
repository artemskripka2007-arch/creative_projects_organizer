
import 'package:flutter/material.dart';

void main() {
  runApp(const CreativeOrganizerApp());
}

/// Навчальний стартовий екран для лабораторної роботи №1 (варіант 26).
/// Дані на екрані демонстраційні; створення та збереження проєктів
/// плануються для наступних лабораторних робіт.
class CreativeOrganizerApp extends StatelessWidget {
  const CreativeOrganizerApp({super.key});

  static const Color forest = Color(0xFF075C48);
  static const Color ink = Color(0xFF19352B);
  static const Color muted = Color(0xFF70847A);
  static const Color background = Color(0xFFF8F8F4);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Creative Space — Органайзер творчих проєктів',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(seedColor: forest),
        fontFamily: 'Roboto',
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CreativeOrganizerApp.background,
        surfaceTintColor: Colors.transparent,
        toolbarHeight: 82,
        titleSpacing: 22,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: CreativeOrganizerApp.forest,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Icon(Icons.auto_awesome, color: Colors.white),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Creative Space',
                    style: TextStyle(
                      color: CreativeOrganizerApp.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Органайзер творчих проєктів',
                    style: TextStyle(
                      color: CreativeOrganizerApp.muted,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Твори у своєму\nритмі.',
                    style: TextStyle(
                      color: CreativeOrganizerApp.ink,
                      fontSize: 33,
                      height: 1.04,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Місце, де натхнення перетворюється на план.',
                    style: TextStyle(
                      color: CreativeOrganizerApp.muted,
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Stack(
                      children: [
                        AspectRatio(
                          aspectRatio: 1.85,
                          child: Image.asset(
                            'assets/images/creative_materials.jpg',
                            fit: BoxFit.cover,
                            width: double.infinity,
                            semanticLabel: 'Пензлі, фарби та палітра художника',
                          ),
                        ),
                        const Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, Color(0xB9000000)],
                              ),
                            ),
                          ),
                        ),
                        const Positioned(
                          left: 18,
                          bottom: 16,
                          child: Text(
                            'Ідеї варті втілення',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  const Text(
                    'Плануй творчість',
                    style: TextStyle(
                      color: CreativeOrganizerApp.ink,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'У майбутньому органайзер допоможе впорядковувати:',
                    style: TextStyle(
                      color: CreativeOrganizerApp.muted,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const FeatureCard(
                    icon: Icons.checklist_rounded,
                    title: 'Етапи роботи',
                    description: 'Розподіляй творчий задум на послідовні завдання.',
                    iconBackground: Color(0xFFE7F0EA),
                  ),
                  const SizedBox(height: 12),
                  const FeatureCard(
                    icon: Icons.palette_outlined,
                    title: 'Матеріали',
                    description: 'Збирай перелік потрібних інструментів і ресурсів.',
                    iconBackground: Color(0xFFF0E8FB),
                  ),
                  const SizedBox(height: 12),
                  const FeatureCard(
                    icon: Icons.event_outlined,
                    title: 'Строки виконання',
                    description: 'Визначай дедлайни й плануй завершення роботи.',
                    iconBackground: Color(0xFFFDEADB),
                  ),
                  const SizedBox(height: 25),
                  const ExampleProjectCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class FeatureCard extends StatelessWidget {
  const FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.iconBackground,
    super.key,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color iconBackground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE7EAE5)),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: CreativeOrganizerApp.forest),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    color: CreativeOrganizerApp.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.35,
                    color: CreativeOrganizerApp.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ExampleProjectCard extends StatelessWidget {
  const ExampleProjectCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF2EC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'ПРИКЛАД МАЙБУТНЬОГО ПРОЄКТУ',
            style: TextStyle(
              color: CreativeOrganizerApp.forest,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'Акварельний постер',
            style: TextStyle(
              color: CreativeOrganizerApp.ink,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Етапи: ескіз → малювання → оформлення',
            style: TextStyle(
              color: CreativeOrganizerApp.muted,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Матеріали: папір, акварель, пензлі',
            style: TextStyle(
              color: CreativeOrganizerApp.muted,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Строк: 7 листопада 2026 року',
            style: TextStyle(
              color: CreativeOrganizerApp.muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
