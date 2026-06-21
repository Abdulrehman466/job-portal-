import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../applications/domain/entities/application_entity.dart';
import '../../../applications/presentation/providers/application_provider.dart';

/// Recruiter view of everyone who applied to a specific job posting.
/// Lets the recruiter move applicants through the pipeline (under review
/// -> shortlisted -> interview -> offered/rejected) and open their resume.
class JobApplicantsScreen extends ConsumerWidget {
  final String jobId;
  const JobApplicantsScreen({super.key, required this.jobId});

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
  Widget build(BuildContext context, WidgetRef ref) {
    final applicantsAsync = ref.watch(applicantsForJobProvider(jobId));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Applicants')),
      body: applicantsAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (applicants) {
          if (applicants.isEmpty) {
            return const EmptyState(
              icon: Icons.people_outline_rounded,
              title: 'No applicants yet',
              subtitle: 'Once candidates apply for this job, they will show up here.',
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: applicants.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, i) {
              final a = applicants[i];
              final color = AppColors.statusColor(a.status.name);
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(child: Text(a.applicantName.isNotEmpty ? a.applicantName[0].toUpperCase() : '?')),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(a.applicantName, style: theme.textTheme.titleMedium),
                                Text(a.applicantEmail, style: theme.textTheme.bodyMedium),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
                            child: Text(_label(a.status), style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text('Applied ${DateFormatter.timeAgo(a.appliedAt)}', style: theme.textTheme.bodyMedium),
                      if (a.coverLetter != null && a.coverLetter!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(a.coverLetter!, maxLines: 3, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyLarge),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: a.resumeUrl.isEmpty ? null : () => launchUrl(Uri.parse(a.resumeUrl), mode: LaunchMode.externalApplication),
                            icon: const Icon(Icons.description_outlined, size: 18),
                            label: const Text('View resume'),
                          ),
                          const Spacer(),
                          PopupMenuButton<ApplicationStatus>(
                            icon: const Icon(Icons.more_vert_rounded),
                            onSelected: (status) {
                              ref.read(applicationControllerProvider.notifier).updateStatus(a.id, status);
                              ref.invalidate(applicantsForJobProvider(jobId));
                            },
                            itemBuilder: (context) => ApplicationStatus.values
                                .where((s) => s != ApplicationStatus.applied && s != ApplicationStatus.withdrawn)
                                .map((s) => PopupMenuItem(value: s, child: Text('Move to ${_label(s)}')))
                                .toList(),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
