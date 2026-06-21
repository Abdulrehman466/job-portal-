import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/job_provider.dart';
import '../widgets/filter_bottom_sheet.dart';
import '../widgets/job_card.dart';

class JobListScreen extends ConsumerStatefulWidget {
  const JobListScreen({super.key});

  @override
  ConsumerState<JobListScreen> createState() => _JobListScreenState();
}

class _JobListScreenState extends ConsumerState<JobListScreen> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(() {
      if (_scrollCtrl.position.pixels >= _scrollCtrl.position.maxScrollExtent - 300) {
        ref.read(jobListControllerProvider.notifier).loadMore();
      }
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _submitSearch(String value) {
    final current = ref.read(jobFilterProvider);
    ref.read(jobFilterProvider.notifier).state = current.copyWith(query: value.trim());
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(jobListControllerProvider);
    final filter = ref.watch(jobFilterProvider);
    final user = ref.watch(currentUserProvider);
    final columns = Responsive.gridColumns(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Hi, ${user?.name.split(' ').first ?? 'there'} 👋'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.read(jobListControllerProvider.notifier).refresh(),
        child: ResponsiveCenter(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchCtrl,
                        onSubmitted: _submitSearch,
                        decoration: InputDecoration(
                          hintText: 'Search jobs, companies, skills',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchCtrl.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () {
                                    _searchCtrl.clear();
                                    _submitSearch('');
                                  },
                                )
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Stack(
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Theme.of(context).dividerColor),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.tune_rounded),
                            onPressed: () => FilterBottomSheet.show(context),
                          ),
                        ),
                        if (filter.activeFilterCount > 0)
                          Positioned(
                            right: 4,
                            top: 4,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                              child: Text('${filter.activeFilterCount}',
                                  style: const TextStyle(fontSize: 9, color: Colors.white)),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(child: _buildList(state, columns)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildList(JobListState state, int columns) {
    if (state.isLoading && state.jobs.isEmpty) {
      return ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: 5,
        itemBuilder: (_, __) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Container(
            height: 160,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      );
    }

    if (state.error != null && state.jobs.isEmpty) {
      return ErrorView(message: state.error!, onRetry: () => ref.read(jobListControllerProvider.notifier).refresh());
    }

    if (state.jobs.isEmpty) {
      return const EmptyState(
        icon: Icons.search_off_rounded,
        title: 'No jobs found',
        subtitle: 'Try adjusting your search or filters to see more results.',
      );
    }

    if (columns > 1) {
      return GridView.builder(
        controller: _scrollCtrl,
        padding: const EdgeInsets.all(16),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisExtent: 210,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
        ),
        itemCount: state.jobs.length,
        itemBuilder: (context, i) => JobCard(job: state.jobs[i], onTap: () => context.push('/job/${state.jobs[i].id}')),
      );
    }

    return ListView.separated(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(16),
      itemCount: state.jobs.length + (state.hasMore ? 1 : 0),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i >= state.jobs.length) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2.2)),
          );
        }
        return JobCard(job: state.jobs[i], onTap: () => context.push('/job/${state.jobs[i].id}'));
      },
    );
  }
}
