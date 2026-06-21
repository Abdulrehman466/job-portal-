import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../applications/presentation/screens/apply_screen.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookmarks/presentation/providers/bookmark_provider.dart';
import '../providers/job_provider.dart';

class JobDetailScreen extends ConsumerWidget {
  final String jobId;
  const JobDetailScreen({super.key, required this.jobId});

  String _jobTypeLabel(JobType t) => switch (t) {
        JobType.fullTime => 'Full-time',
        JobType.partTime => 'Part-time',
        JobType.contract => 'Contract',
        JobType.internship => 'Internship',
        JobType.remote => 'Remote',
      };

  String _expLabel(ExperienceLevel e) => switch (e) {
        ExperienceLevel.entry => 'Entry level',
        ExperienceLevel.mid => 'Mid level',
        ExperienceLevel.senior => 'Senior',
        ExperienceLevel.lead => 'Lead',
        ExperienceLevel.executive => 'Executive',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobAsync = ref.watch(jobDetailProvider(jobId));
    final user = ref.watch(currentUserProvider);
    final theme = Theme.of(context);

    return Scaffold(
      body: jobAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (job) {
          if (job == null) return const ErrorView(message: 'Job not found.');
          final isBookmarked = ref.watch(isBookmarkedProvider(job.id));

          return ResponsiveCenter(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  expandedHeight: 0,
                  title: const Text('Job details'),
                  actions: [
                    IconButton(
                      icon: Icon(isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
                      onPressed: () => ref.read(bookmarkControllerProvider.notifier).toggle(job.id),
                    ),
                    IconButton(icon: const Icon(Icons.share_outlined), onPressed: () {}),
                  ],
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 56,
                              width: 56,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(Icons.business_rounded, color: theme.colorScheme.primary, size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(job.title, style: theme.textTheme.headlineSmall),
                                  const SizedBox(height: 4),
                                  InkWell(
                                    onTap: () => context.push('/company/${job.companyId}'),
                                    child: Text(job.companyName,
                                        style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.primary)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            _Chip(icon: Icons.location_on_outlined, label: job.isRemote ? 'Remote' : job.location),
                            _Chip(icon: Icons.work_outline_rounded, label: _jobTypeLabel(job.jobType)),
                            _Chip(icon: Icons.trending_up_rounded, label: _expLabel(job.experienceLevel)),
                            _Chip(icon: Icons.payments_outlined, label: job.salaryRange),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            _StatBox(label: 'Posted', value: DateFormatter.timeAgo(job.postedAt)),
                            _StatBox(label: 'Applicants', value: '${job.applicantsCount}'),
                            _StatBox(label: 'Views', value: '${job.viewsCount}'),
                          ],
                        ),
                        const SizedBox(height: 28),
                        _Section(title: 'Job description', body: job.description),
                        if (job.responsibilities.isNotEmpty)
                          _BulletSection(title: 'Responsibilities', items: job.responsibilities),
                        if (job.requirements.isNotEmpty)
                          _BulletSection(title: 'Requirements', items: job.requirements),
                        if (job.skills.isNotEmpty) ...[
                          Text('Skills', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: job.skills.map((s) => Chip(label: Text(s))).toList(),
                          ),
                          const SizedBox(height: 24),
                        ],
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: jobAsync.maybeWhen(
        data: (job) {
          if (job == null) return null;
          final isRecruiter = user?.role == UserRole.recruiter;
          if (isRecruiter) return null;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
              child: PrimaryButton(
                label: 'Apply now',
                icon: Icons.send_rounded,
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ApplyScreen(job: job))),
              ),
            ),
          );
        },
        orElse: () => null,
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: Icon(icon, size: 16),
      label: Text(label),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value, style: theme.textTheme.titleLarge),
          Text(label, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          Text(body, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _BulletSection extends StatelessWidget {
  final String title;
  final List<String> items;
  const _BulletSection({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          ...items.map((i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(i, style: theme.textTheme.bodyLarge)),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
