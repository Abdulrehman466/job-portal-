import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../bookmarks/presentation/providers/bookmark_provider.dart';
import '../../domain/entities/job_entity.dart';

class JobCard extends ConsumerWidget {
  final JobEntity job;
  final VoidCallback onTap;

  const JobCard({super.key, required this.job, required this.onTap});

  String _jobTypeLabel(JobType t) {
    switch (t) {
      case JobType.fullTime:
        return 'Full-time';
      case JobType.partTime:
        return 'Part-time';
      case JobType.contract:
        return 'Contract';
      case JobType.internship:
        return 'Internship';
      case JobType.remote:
        return 'Remote';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isBookmarked = ref.watch(isBookmarkedProvider(job.id));

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: job.companyLogo.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(job.companyLogo, fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Icon(Icons.business_rounded, color: theme.colorScheme.primary)),
                          )
                        : Icon(Icons.business_rounded, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(job.title,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 2),
                        Text(job.companyName,
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                      color: isBookmarked ? theme.colorScheme.primary : null,
                    ),
                    onPressed: () => ref.read(bookmarkControllerProvider.notifier).toggle(job.id),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _MetaChip(icon: Icons.location_on_outlined, label: job.isRemote ? 'Remote' : job.location),
                  _MetaChip(icon: Icons.work_outline_rounded, label: _jobTypeLabel(job.jobType)),
                  _MetaChip(icon: Icons.payments_outlined, label: job.salaryRange),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(DateFormatter.timeAgo(job.postedAt), style: theme.textTheme.bodyMedium),
                  const SizedBox(width: 12),
                  Icon(Icons.people_outline_rounded, size: 14, color: theme.textTheme.bodyMedium?.color),
                  const SizedBox(width: 4),
                  Text('${job.applicantsCount} applicants', style: theme.textTheme.bodyMedium),
                  const Spacer(),
                  if (job.deadline != null && job.deadline!.difference(DateTime.now()).inDays <= 5)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('Closing soon',
                          style: TextStyle(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: theme.textTheme.bodyMedium?.color),
          const SizedBox(width: 4),
          Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
