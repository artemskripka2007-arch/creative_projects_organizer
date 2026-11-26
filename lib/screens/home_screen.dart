import 'package:flutter/material.dart';
import '../core/services/auth_repository.dart';
import '../core/services/analytics_service.dart';
import '../core/theme/app_theme.dart';
import '../core/widgets/project_card.dart';
import 'profile_screen.dart';

/// F07. Головна сторінка з демонстраційними даними та навігацією.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();
    AnalyticsService.instance.logScreen('home').catchError((Object _) {});
  }

  void _selectTab(int value) {
    setState(() => _selectedIndex = value);
    const tabs = ['home', 'projects', 'deadlines', 'profile'];
    AnalyticsService.instance.logTab(tabs[value]).catchError((Object _) {});
  }

  Future<void> _logout() async {
    if (_loggingOut) return;
    setState(() => _loggingOut = true);
    try {
      await AuthRepository.instance.signOut();
      // AuthGate самостійно поверне користувача до входу.
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Не вдалося вийти: $error'),
      ));
      }
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardTab(onOpenProjects: () => _selectTab(1)),
      const ProjectsTab(),
      const DeadlinesTab(),
      ProfileScreen(onLogout: _logout),
    ];

    const destinations = [
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home_rounded),
        label: 'Головна',
      ),
      NavigationDestination(
        icon: Icon(Icons.folder_open_outlined),
        selectedIcon: Icon(Icons.folder_rounded),
        label: 'Проєкти',
      ),
      NavigationDestination(
        icon: Icon(Icons.event_outlined),
        selectedIcon: Icon(Icons.event_rounded),
        label: 'Строки',
      ),
      NavigationDestination(
        icon: Icon(Icons.person_outline_rounded),
        selectedIcon: Icon(Icons.person_rounded),
        label: 'Профіль',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 720;
        final content = IndexedStack(index: _selectedIndex, children: pages);
        return Scaffold(
          body: SafeArea(
            child: isWide
                ? Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _selectedIndex,
                        onDestinationSelected: _selectTab,
                        labelType: NavigationRailLabelType.all,
                        backgroundColor: Colors.white,
                        leading: const Padding(
                          padding: EdgeInsets.symmetric(vertical: 18),
                          child: Icon(Icons.auto_awesome, color: AppTheme.forest, size: 30),
                        ),
                        destinations: const [
                          NavigationRailDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home_rounded),
                            label: Text('Головна'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.folder_open_outlined),
                            selectedIcon: Icon(Icons.folder_rounded),
                            label: Text('Проєкти'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.event_outlined),
                            selectedIcon: Icon(Icons.event_rounded),
                            label: Text('Строки'),
                          ),
                          NavigationRailDestination(
                            icon: Icon(Icons.person_outline_rounded),
                            selectedIcon: Icon(Icons.person_rounded),
                            label: Text('Профіль'),
                          ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(child: content),
                    ],
                  )
                : content,
          ),
          bottomNavigationBar: isWide
              ? null
              : NavigationBar(
                  selectedIndex: _selectedIndex,
                  onDestinationSelected: _selectTab,
                  destinations: destinations,
                ),
        );
      },
    );
  }
}

class DashboardTab extends StatelessWidget {
  const DashboardTab({required this.onOpenProjects, super.key});

  final VoidCallback onOpenProjects;

  @override
  Widget build(BuildContext context) {
    return _PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            title: 'Привіт, ${AuthRepository.instance.currentUser?.displayName?.split(' ').first ?? 'творчець'}!',
            subtitle: 'Натхнення починається з плану',
          ),
          const SizedBox(height: 22),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 2.1,
                  child: Image.asset(
                    'assets/images/creative_materials.jpg',
                    fit: BoxFit.cover,
                    width: double.infinity,
                    semanticLabel: 'Матеріали для творчості',
                  ),
                ),
                const Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Color(0xA9000000)],
                      ),
                    ),
                  ),
                ),
                const Positioned(
                  left: 20,
                  bottom: 18,
                  right: 16,
                  child: Text(
                    'Твори у своєму ритмі',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Row(
            children: [
              Expanded(child: _MetricCard(number: '3', label: 'Проєкти')),
              SizedBox(width: 10),
              Expanded(child: _MetricCard(number: '7/12', label: 'Етапи')),
              SizedBox(width: 10),
              Expanded(child: _MetricCard(number: '2', label: 'На тижні')),
            ],
          ),
          const SizedBox(height: 27),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Продовжити роботу',
                  style: TextStyle(
                    color: AppTheme.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(onPressed: onOpenProjects, child: const Text('Усі проєкти')),
            ],
          ),
          const SizedBox(height: 10),
          ProjectCard(
            title: 'Акварельний постер',
            subtitle: '4 із 6 етапів · до 12 листопада',
            progress: 4 / 6,
            icon: Icons.brush_outlined,
            onTap: onOpenProjects,
          ),
          const SizedBox(height: 12),
          const Text(
            'Дані демонстраційні. Збереження проєктів буде додано в наступних роботах.',
            style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class ProjectsTab extends StatelessWidget {
  const ProjectsTab({super.key});

  void _showDemo(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Демонстраційний режим: керування проєктами буде додано пізніше.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Header(title: 'Мої проєкти', subtitle: 'Усі творчі ідеї в одному місці'),
          const SizedBox(height: 22),
          ProjectCard(
            title: 'Акварельний постер',
            subtitle: 'Ілюстрація · 4 із 6 етапів',
            progress: 4 / 6,
            icon: Icons.brush_outlined,
            onTap: () => _showDemo(context),
          ),
          ProjectCard(
            title: 'Керамічна чашка',
            subtitle: 'Кераміка · 2 із 4 етапів',
            progress: 0.5,
            icon: Icons.local_cafe_outlined,
            onTap: () => _showDemo(context),
          ),
          ProjectCard(
            title: 'Фотоальбом',
            subtitle: 'Фотографія · завершено',
            progress: 1,
            icon: Icons.photo_library_outlined,
            onTap: () => _showDemo(context),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showDemo(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Новий проєкт'),
            ),
          ),
        ],
      ),
    );
  }
}

class DeadlinesTab extends StatelessWidget {
  const DeadlinesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return _PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Header(title: 'Мої строки', subtitle: 'Найближчі етапи та дедлайни'),
          const SizedBox(height: 22),
          const _DeadlineCard(
            date: '10 листопада 2026',
            title: 'Додати деталі',
            project: 'Акварельний постер',
          ),
          const SizedBox(height: 12),
          const _DeadlineCard(
            date: '12 листопада 2026',
            title: 'Завершити акварельний постер',
            project: 'Акварельний постер',
          ),
          const SizedBox(height: 16),
          const Text('Дати та події наведені як приклад.',
              style: TextStyle(color: AppTheme.muted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _PageContainer extends StatelessWidget {
  const _PageContainer({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 36),
          children: [child],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w900,
              color: AppTheme.ink,
            )),
        const SizedBox(height: 6),
        Text(subtitle,
            style: const TextStyle(fontSize: 14, color: AppTheme.muted)),
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.number, required this.label});
  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.paleGreen,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(number,
              style: const TextStyle(
                  color: AppTheme.forest,
                  fontSize: 24,
                  fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.ink, fontSize: 12)),
        ],
      ),
    );
  }
}

class _DeadlineCard extends StatelessWidget {
  const _DeadlineCard({required this.date, required this.title, required this.project});
  final String date;
  final String title;
  final String project;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          const Icon(Icons.event_available_outlined, color: AppTheme.forest, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date,
                    style: const TextStyle(
                        color: AppTheme.forest,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 5),
                Text(title,
                    style: const TextStyle(
                        color: AppTheme.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800)),
                const SizedBox(height: 3),
                Text(project,
                    style: const TextStyle(color: AppTheme.muted, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
