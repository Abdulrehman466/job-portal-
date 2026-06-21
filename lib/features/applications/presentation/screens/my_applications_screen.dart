import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../domain/entities/application_entity.dart';
import '../providers/application_provider.dart';

/// Job-seeker-facing application tracker: groups applications by status
/// tabs and lets the user view the full status timeline / withdraw.
class MyApplicationsScreen extends ConsumerStatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  ConsumerState<MyApplicationsScreen> createState() => _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends ConsumerState<MyApplicationsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 4, vsync: this);

  List<ApplicationEntity> _filter(List<ApplicationEntity> all, int tab) {
    switch (tab) {
      case 1:
        return all.where((a) => a.status == ApplicationStatus.applied || a.status == ApplicationStatus.underReview).toList();
      case 2:
        return all.where((a) => a.status == ApplicationStatus.shortlisted || a.status == ApplicationStatus.interview).toList();
      case 3:
        return all.where((a) => a.status == ApplicationStatus.offered || a.status == ApplicationStatus.rejected || a.status == ApplicationStatus.withdrawn).toList();
      default:
        return all;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appsAsync = ref.watch(myApplicationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Applications'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'In review'),
            Tab(text: 'Interviewing'),
            Tab(text: 'Closed'),
          ],
        ),
      ),
      body: ResponsiveCenter(
        child: appsAsync.when(
          loading: () => const LoadingIndicator(),
          error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(myApplicationsProvider)),
          data: (apps) {
            if (apps.isEmpty) {
              return const EmptyState(
                icon: Icons.assignment_outlined,
                title: 'No applications yet',
                subtitle: 'Jobs you apply to will show up here so you can track their progress.',
              );
            }
            return TabBarView(
              controller: _tabController,
              children: List.generate(4, (tab) {
                final list = _filter(apps, tab);
                if (list.isEmpty) {
                  return const EmptyState(icon: Icons.inbox_outlined, title: 'Nothing here', subtitle: 'No applications in this category yet.');
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(myApplicationsProvider),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: list.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, i) => _ApplicationTile(application: list[i]),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}

class _ApplicationTile extends StatelessWidget {
  final ApplicationEntity application;
  const _ApplicationTile({required this.application});

  String _label(ApplicationStatus s) => switch (s) {
        ApplicationStatus.applied => 'Applied',
        ApplicationStatus.underReview => 'Under review',
        ApplicationStatus.shortlisted => 'Shortlisted',
        ApplicationStatus.interview => 'Interview',
        ApplicationStatus.offered => 'Offered',
        ApplicationStatus.rejected => 'Rejected',
        ApplicationStatus.withdrawn => 'Withdrawn',
      };

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(application.status.name);
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => showModalBottomSheet(
          context: context,
          builder: (_) => _TimelineSheet(application: application),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.business_rounded, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(application.jobTitle, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(application.companyName, style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 4),
                    Text('Applied ${DateFormatter.timeAgo(application.appliedAt)}', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                child: Text(_label(application.status), style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineSheet extends ConsumerWidget {
  final ApplicationEntity application;
  const _TimelineSheet({required this.application});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final events = [
      ApplicationStatusEvent(status: ApplicationStatus.applied, date: application.appliedAt),
      ...application.timeline,
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(application.jobTitle, style: theme.textTheme.headlineSmall),
            Text(application.companyName, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 20),
            ...events.map((e) => _TimelineStep(event: e)),
            const SizedBox(height: 12),
            if (application.status != ApplicationStatus.withdrawn && application.status != ApplicationStatus.rejected)
              OutlinedButton.icon(
                onPressed: () async {
                  await ref.read(applicationControllerProvider.notifier).withdraw(application.id);
                  ref.invalidate(myApplicationsProvider);
                  if (context.mounted) Navigator.pop(context);
                },
                icon: const Icon(Icons.undo_rounded),
                label: const Text('Withdraw application'),
              ),
          ],
        ),
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  final ApplicationStatusEvent event;
  const _TimelineStep({required this.event});

  String _label(ApplicationStatus s) => switch (s) {
        ApplicationStatus.applied => 'Application submitted',
        ApplicationStatus.underReview => 'Under review',
        ApplicationStatus.shortlisted => 'Shortlisted',
        ApplicationStatus.interview => 'Interview scheduled',
        ApplicationStatus.offered => 'Offer extended',
        ApplicationStatus.rejected => 'Application rejected',
        ApplicationStatus.withdrawn => 'Application withdrawn',
      };

  @override
  Widget build(BuildContext context) {
    final color = AppColors.statusColor(event.status.name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(height: 10, width: 10, margin: const EdgeInsets.only(top: 4), decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_label(event.status), style: Theme.of(context).textTheme.titleMedium),
                Text(DateFormatter.shortDate(event.date), style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
