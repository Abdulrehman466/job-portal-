import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../providers/recruiter_provider.dart';

/// Recruiter analytics dashboard: applications trend (line chart),
/// pipeline status breakdown (pie chart), and applicants-per-job
/// (horizontal bars) — all computed client-side in [recruiterAnalyticsProvider].
class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  String _statusLabel(ApplicationStatus s) => switch (s) {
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
    final analyticsAsync = ref.watch(recruiterAnalyticsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Analytics')),
      body: analyticsAsync.when(
        loading: () => const LoadingIndicator(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (a) {
          if (a.totalJobs == 0) {
            return const Center(child: Text('Post jobs to see analytics here.'));
          }
          final maxY = (a.applicationsOverTime.map((e) => e.value).fold<int>(0, (m, v) => v > m ? v : m)).toDouble();

          return ResponsiveCenter(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text('Applications — last 14 days', style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                SizedBox(
                  height: 200,
                  child: LineChart(
                    LineChartData(
                      minY: 0,
                      maxY: maxY < 4 ? 4 : maxY + 2,
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      titlesData: const FlTitlesData(
                        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: [
                            for (int i = 0; i < a.applicationsOverTime.length; i++)
                              FlSpot(i.toDouble(), a.applicationsOverTime[i].value.toDouble()),
                          ],
                          isCurved: true,
                          color: theme.colorScheme.primary,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(show: true, color: theme.colorScheme.primary.withValues(alpha: 0.1)),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text('Pipeline breakdown', style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                if (a.statusBreakdown.isEmpty)
                  const Text('No applicants yet.')
                else
                  SizedBox(
                    height: 220,
                    child: Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 38,
                              sections: a.statusBreakdown.entries
                                  .map((e) => PieChartSectionData(
                                        value: e.value.toDouble(),
                                        color: AppColors.statusColor(e.key.name),
                                        title: '${e.value}',
                                        radius: 60,
                                        titleStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                                      ))
                                  .toList(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: a.statusBreakdown.entries
                                .map((e) => Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          Container(height: 10, width: 10, decoration: BoxDecoration(color: AppColors.statusColor(e.key.name), shape: BoxShape.circle)),
                                          const SizedBox(width: 8),
                                          Expanded(child: Text('${_statusLabel(e.key)} (${e.value})', style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis)),
                                        ],
                                      ),
                                    ))
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 32),
                Text('Applicants per job', style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                ...a.applicantsPerJob.entries.map((e) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.key, style: theme.textTheme.bodyLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 6),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: a.totalApplicants == 0 ? 0 : e.value / (a.applicantsPerJob.values.fold(0, (m, v) => v > m ? v : m) == 0 ? 1 : a.applicantsPerJob.values.fold(0, (m, v) => v > m ? v : m)),
                              minHeight: 8,
                              backgroundColor: theme.dividerColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text('${e.value} applicants', style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    )),
              ],
            ),
          );
        },
      ),
    );
  }
}
