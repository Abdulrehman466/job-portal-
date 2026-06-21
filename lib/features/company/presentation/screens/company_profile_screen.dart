import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../jobs/presentation/providers/job_provider.dart';
import '../../../jobs/presentation/widgets/job_card.dart';
import '../providers/company_provider.dart';

class CompanyProfileScreen extends ConsumerWidget {
  final String companyId;
  const CompanyProfileScreen({super.key, required this.companyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companyAsync = ref.watch(companyByIdProvider(companyId));
    final jobsAsync = ref.watch(companyJobsProvider(companyId));
    final theme = Theme.of(context);

    return Scaffold(
      body: companyAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (company) {
          if (company == null) return const ErrorView(message: 'Company not found.');
          return ResponsiveCenter(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(pinned: true, title: Text(company.name), expandedHeight: 0),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 64,
                              width: 64,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(Icons.business_rounded, size: 32, color: theme.colorScheme.primary),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(company.name, style: theme.textTheme.headlineSmall),
                                  if (company.industry.isNotEmpty) Text(company.industry, style: theme.textTheme.bodyMedium),
                                  if (company.rating > 0)
                                    Row(
                                      children: [
                                        const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                                        Text(' ${company.rating.toStringAsFixed(1)} (${company.reviewsCount} reviews)',
                                            style: theme.textTheme.bodyMedium),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 20,
                          runSpacing: 12,
                          children: [
                            if (company.location.isNotEmpty) _InfoItem(icon: Icons.location_on_outlined, label: company.location),
                            if (company.size.isNotEmpty) _InfoItem(icon: Icons.groups_outlined, label: company.size),
                            if (company.foundedYear > 0) _InfoItem(icon: Icons.calendar_today_outlined, label: 'Founded ${company.foundedYear}'),
                            if (company.website.isNotEmpty) _InfoItem(icon: Icons.link_rounded, label: company.website),
                          ],
                        ),
                        if (company.about.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Text('About', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text(company.about, style: theme.textTheme.bodyLarge),
                        ],
                        if (company.benefits.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Text('Benefits & perks', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: company.benefits.map((b) => Chip(label: Text(b))).toList(),
                          ),
                        ],
                        const SizedBox(height: 28),
                        Text('Open positions', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                jobsAsync.when(
                  loading: () => const SliverToBoxAdapter(child: LoadingIndicator()),
                  error: (e, _) => SliverToBoxAdapter(child: ErrorView(message: e.toString())),
                  data: (jobs) {
                    if (jobs.isEmpty) {
                      return const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(child: Text('No open positions right now.')),
                        ),
                      );
                    }
                    return SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      sliver: SliverList.separated(
                        itemCount: jobs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, i) => JobCard(job: jobs[i], onTap: () => context.push('/job/${jobs[i].id}')),
                      ),
                    );
                  },
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoItem({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).textTheme.bodyMedium?.color),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
