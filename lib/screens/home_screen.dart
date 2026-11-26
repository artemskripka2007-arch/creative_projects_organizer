import 'project_details_screen.dart';
import '../providers/projects_provider.dart';
import 'projects_screen.dart';

import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';

import 'package:flutter/material.dart';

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
      await context.read<AuthProvider>().signOut();
      // AuthGate самостійно поверне користувача до входу.
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Не вдалося вийти: $error')));
      }
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardTab(onOpenProjects: () => _selectTab(1)),
      const ProjectsScreen(),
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
                          child: Icon(
                            Icons.auto_awesome,
                            color: AppTheme.forest,
                            size: 30,
                          ),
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
    final provider = context.watch<ProjectsProvider>();
    final activeProjects = provider.projects
        .where((p) => !p.isCompleted)
        .toList();

    return _PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Header(
            title:
                'Привіт, ${context.watch<AuthProvider>().user?.displayName?.split(' ').first ?? 'творчець'}!',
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
              Expanded(
                child: _MetricCard(number: '3', label: 'Проєкти'),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _MetricCard(number: '7/12', label: 'Етапи'),
              ),
              SizedBox(width: 10),
              Expanded(
                child: _MetricCard(number: '2', label: 'На тижні'),
              ),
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
              TextButton(
                onPressed: onOpenProjects,
                child: const Text('Усі проєкти'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (activeProjects.isEmpty) const Text('Немає активних проєктів'),

          ...activeProjects
              .take(3)
              .map(
                (project) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ProjectCard(
                    title: project.title,
                    subtitle:
                        '${project.completedStages} із '
                        '${project.stages.length} етапів · '
                        'до ${project.deadline.day}.'
                        '${project.deadline.month}',
                    progress: project.progress,
                    icon: Icons.palette_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProjectDetailsScreen(
                            projectId: project.id,
                            projectsProvider: provider,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
          const SizedBox(height: 12),
          const Text(
            'Плануй, створюй та відстежуй свої творчі проєкти.',
            style: TextStyle(color: AppTheme.muted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class DeadlinesTab extends StatelessWidget {
  const DeadlinesTab({super.key});

  String formatDate(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}.'
      '${date.month.toString().padLeft(2, '0')}.'
      '${date.year}';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProjectsProvider>();

    final deadlines =
        <({DateTime date, String title, String project, String projectId})>[];

    for (final project in provider.projects) {
      if (!project.isCompleted) {
        deadlines.add((
          date: project.deadline,
          title: 'Завершити проєкт',
          project: project.title,
          projectId: project.id,
        ));
      }

      for (final stage in project.stages) {
        if (!stage.isCompleted) {
          deadlines.add((
            date: stage.dueDate,
            title: stage.title,
            project: project.title,
            projectId: project.id,
          ));
        }
      }
    }

    deadlines.sort((a, b) => a.date.compareTo(b.date));

    return _PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Header(
            title: 'Мої строки',
            subtitle: 'Найближчі етапи та дедлайни',
          ),
          const SizedBox(height: 22),

          if (deadlines.isEmpty)
            const Center(child: Text('Немає незавершених завдань')),

          ...deadlines.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProjectDetailsScreen(
                        projectId: item.projectId,
                        projectsProvider: provider,
                      ),
                    ),
                  );
                },
                child: _DeadlineCard(
                  date: formatDate(item.date),
                  title: item.title,
                  project: item.project,
                ),
              ),
            ),
          ),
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
        Text(
          title,
          style: const TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w900,
            color: AppTheme.ink,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 14, color: AppTheme.muted),
        ),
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
          Text(
            number,
            style: const TextStyle(
              color: AppTheme.forest,
              fontSize: 24,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppTheme.ink, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _DeadlineCard extends StatelessWidget {
  const _DeadlineCard({
    required this.date,
    required this.title,
    required this.project,
  });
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
          const Icon(
            Icons.event_available_outlined,
            color: AppTheme.forest,
            size: 30,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    color: AppTheme.forest,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppTheme.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  project,
                  style: const TextStyle(color: AppTheme.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
