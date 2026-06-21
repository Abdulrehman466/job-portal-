import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/offline_banner.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookmarks/presentation/screens/bookmarks_screen.dart';
import '../../../applications/presentation/screens/my_applications_screen.dart';
import '../../../jobs/presentation/screens/job_list_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../recruiter/presentation/screens/recruiter_dashboard_screen.dart';
import '../../../../core/constants/app_constants.dart';

/// Root scaffold with a bottom nav bar (mobile) or a side nav rail
/// (tablet/desktop) — the tab set adapts based on the signed-in user's
/// role (job seeker vs recruiter).
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isRecruiter = user?.role == UserRole.recruiter;

    final destinations = isRecruiter
        ? const [
            _Dest(icon: Icons.work_outline_rounded, selectedIcon: Icons.work_rounded, label: 'Jobs'),
            _Dest(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard_rounded, label: 'Dashboard'),
            _Dest(icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, label: 'Profile'),
          ]
        : const [
            _Dest(icon: Icons.work_outline_rounded, selectedIcon: Icons.work_rounded, label: 'Jobs'),
            _Dest(icon: Icons.bookmark_border_rounded, selectedIcon: Icons.bookmark_rounded, label: 'Saved'),
            _Dest(icon: Icons.assignment_outlined, selectedIcon: Icons.assignment_rounded, label: 'Applications'),
            _Dest(icon: Icons.person_outline_rounded, selectedIcon: Icons.person_rounded, label: 'Profile'),
          ];

    final pages = isRecruiter
        ? const [JobListScreen(), RecruiterDashboardScreen(), ProfileScreen()]
        : const [JobListScreen(), BookmarksScreen(), MyApplicationsScreen(), ProfileScreen()];

    final safeIndex = _index < pages.length ? _index : 0;

    if (Responsive.isDesktop(context) || Responsive.isTablet(context)) {
      return Scaffold(
        body: Column(
          children: [
            const OfflineBanner(),
            Expanded(
              child: Row(
                children: [
                  NavigationRail(
                    selectedIndex: safeIndex,
                    onDestinationSelected: (i) => setState(() => _index = i),
                    labelType: NavigationRailLabelType.all,
                    destinations: destinations
                        .map((d) => NavigationRailDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: Text(d.label)))
                        .toList(),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: pages[safeIndex]),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          const OfflineBanner(),
          Expanded(child: pages[safeIndex]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: safeIndex,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: destinations
            .map((d) => NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label))
            .toList(),
      ),
    );
  }
}

class _Dest {
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const _Dest({required this.icon, required this.selectedIcon, required this.label});
}
