import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../jobs/presentation/widgets/job_card.dart';
import '../providers/bookmark_provider.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final jobsAsync = ref.watch(bookmarkedJobsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Jobs')),
      body: ResponsiveCenter(
        child: jobsAsync.when(
          loading: () => const LoadingIndicator(),
          error: (e, _) => ErrorView(message: e.toString(), onRetry: () => ref.invalidate(bookmarkedJobsProvider)),
          data: (jobs) {
            if (jobs.isEmpty) {
              return const EmptyState(
                icon: Icons.bookmark_border_rounded,
                title: 'No saved jobs yet',
                subtitle: 'Tap the bookmark icon on any job to save it here for later.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: jobs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, i) => JobCard(
                job: jobs[i],
                onTap: () => context.push('/job/${jobs[i].id}'),
              ),
            );
          },
        ),
      ),
    );
  }
}
