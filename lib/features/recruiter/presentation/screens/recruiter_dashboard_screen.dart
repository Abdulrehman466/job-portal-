import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../providers/recruiter_provider.dart';

class RecruiterDashboardScreen extends ConsumerWidget {
  const RecruiterDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(myPostedJobsProvider);
    final analyticsAsync = ref.watch(recruiterAnalyticsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recruiter Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.bar_chart_rounded), onPressed: () => context.push('/recruiter/analytics')),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/recruiter/post-job'),
        icon: const Icon(Icons.add),
        label: const Text('Post a job'),
      ),
      body: ResponsiveCenter(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(myPostedJobsProvider);
            ref.invalidate(recruiterAnalyticsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              analyticsAsync.when(
                loading: () => const SizedBox(height: 100, child: LoadingIndicator()),
                error: (e, _) => const SizedBox.shrink(),
                data: (a) => Row(
                  children: [
                    _StatCard(label: 'Active jobs', value: '${a.activeJobs}', icon: Icons.work_outline_rounded, color: AppColors.primary),
                    const SizedBox(width: 12),
                    _StatCard(label: 'Applicants', value: '${a.totalApplicants}', icon: Icons.people_outline_rounded, color: AppColors.secondary),
                    const SizedBox(width: 12),
                    _StatCard(label: 'Total views', value: '${a.totalViews}', icon: Icons.visibility_outlined, color: AppColors.accent),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Text('Your job postings', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              jobsAsync.when(
                loading: () => const LoadingIndicator(),
                error: (e, _) => ErrorView(message: e.toString()),
                data: (jobs) {
                  if (jobs.isEmpty) {
                    return EmptyState(
                      icon: Icons.post_add_rounded,
                      title: 'No jobs posted yet',
                      subtitle: 'Tap "Post a job" to publish your first listing and start receiving applicants.',
                      action: FilledButton(onPressed: () => context.push('/recruiter/post-job'), child: const Text('Post a job')),
                    );
                  }
                  return Column(
                    children: jobs
                        .map((j) => Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                onTap: () => context.push('/recruiter/job/${j.id}/applicants'),
                                title: Text(j.title, style: theme.textTheme.titleMedium),
                                subtitle: Text('${j.location} • Posted ${DateFormatter.timeAgo(j.postedAt)}'),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text('${j.applicantsCount}', style: theme.textTheme.titleMedium),
                                    Text('applicants', style: theme.textTheme.bodyMedium),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),
              const SizedBox(height: 10),
              Text(value, style: Theme.of(context).textTheme.headlineSmall),
              Text(label, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
