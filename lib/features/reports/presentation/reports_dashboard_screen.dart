import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:indiscipleship_admin/core/theme/app_colors.dart';
import 'package:indiscipleship_admin/core/utils/export_helper.dart';
import 'package:indiscipleship_admin/features/lessons/application/lesson_providers.dart';
import '../application/reports_controller.dart';
import 'widgets/reports_date_filter.dart';
import 'widgets/kpi_card.dart';
import 'widgets/registration_trend_chart.dart';

class ReportsDashboardScreen extends ConsumerWidget {
  const ReportsDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsState = ref.watch(reportsControllerProvider);
    final lessonsState = ref.watch(lessonsStreamProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, ref, reportsState.asData?.value),
          Expanded(
            child: reportsState.when(
              data: (state) {
                final summary = state.userGrowthSummary;
                if (summary == null) {
                  return const Center(child: Text('No data available.'));
                }

                final totalCountries = state.locationReports?.length ?? 0;
                final publishedLessonsValue = lessonsState.when(
                  data: (lessons) => lessons
                      .where((lesson) => lesson.isPublished)
                      .length
                      .toString(),
                  loading: () => summary.publishedLessons.toString(),
                  error: (_, _) => 'Unavailable',
                );

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildKpiGrid(
                        summary,
                        totalCountries,
                        publishedLessonsValue,
                      ),
                      if (lessonsState.hasError) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Could not load live lesson counts: ${lessonsState.error}',
                          style: const TextStyle(color: AppColors.error),
                        ),
                      ],
                      const SizedBox(height: 24),
                      if (state.registrationTrends != null)
                        RegistrationTrendChart(
                          trends: state.registrationTrends!,
                        ),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(child: Text('Error: $error')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    WidgetRef ref,
    ReportsState? currentState,
  ) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          const Text(
            'Overview',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const Spacer(),

          PopupMenuButton<String>(
            onSelected: (format) async {
              try {
                final controller = ref.read(reportsControllerProvider.notifier);

                final reportData = await controller
                    .getCountryUserStatusReports();
                if (!context.mounted) return;

                if (reportData.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('No user data available to export.'),
                    ),
                  );
                  return;
                }

                final headers = [
                  'Country',
                  'Total Users',
                  'Active Users',
                  'Disabled Users',
                  'Pending Users',
                  'Non-Active Users',
                ];

                final rows = reportData.map((report) {
                  return [
                    report['country'],
                    report['totalUsers'],
                    report['activeUsers'],
                    report['disabledUsers'],
                    report['pendingUsers'],
                    report['nonActiveUsers'],
                  ];
                }).toList();

                if (format == 'excel') {
                  ExportHelper.exportToExcel(
                    'Country Wise User Report',
                    headers,
                    rows,
                    startDate: currentState?.startDate,
                    endDate: currentState?.endDate,
                  );
                } else if (format == 'csv') {
                  ExportHelper.exportToCsv(
                    'Country Wise User Report',
                    headers,
                    rows,
                    startDate: currentState?.startDate,
                    endDate: currentState?.endDate,
                  );
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Country-wise report exported as ${format.toUpperCase()}.',
                    ),
                  ),
                );
              } catch (e) {
                if (!context.mounted) return;
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Export failed: $e')));
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'excel',
                child: Row(
                  children: [
                    // Icon(Icons.table_chart, color: Colors.green),
                    SizedBox(width: 10),
                    Text('Export as Excel'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'csv',
                child: Row(
                  children: [
                    // Icon(Icons.description, color: Colors.blue),
                    SizedBox(width: 10),
                    Text('Export as CSV'),
                  ],
                ),
              ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.download, color: AppColors.textPrimary, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Export',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(width: 6),
                  Icon(Icons.keyboard_arrow_down, size: 18),
                ],
              ),
            ),
          ),

          const SizedBox(width: 16),
          const ReportsDateFilter(),
        ],
      ),
    );
  }

  Widget _buildKpiGrid(
    dynamic summary,
    int totalCountries,
    String publishedLessonsValue,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = constraints.maxWidth > 1200
            ? 4
            : (constraints.maxWidth > 800 ? 3 : 2);

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 2.5,
          children: [
            KpiCard(
              title: 'Total Users',
              value: summary.totalUsers.toString(),
              icon: Icons.people,
              iconColor: Colors.blue,
            ),
            KpiCard(
              title: 'Countries Represented',
              value: totalCountries.toString(),
              icon: Icons.public,
              iconColor: Colors.purple,
            ),
            KpiCard(
              title: 'New Users Today',
              value: summary.newUsersToday.toString(),
              icon: Icons.person_add,
              iconColor: Colors.green,
            ),
            KpiCard(
              title: 'New Users This Week',
              value: summary.newUsersThisWeek.toString(),
              icon: Icons.trending_up,
              iconColor: Colors.orange,
            ),
            KpiCard(
              title: 'New Users This Month',
              value: summary.newUsersThisMonth.toString(),
              icon: Icons.calendar_month,
              iconColor: Colors.teal,
            ),
            KpiCard(
              title: 'Returning Users',
              value: summary.returningUsers.toString(),
              icon: Icons.replay,
              iconColor: Colors.indigo,
            ),
            KpiCard(
              title: 'Inactive Users',
              value: summary.inactiveUsers.toString(),
              icon: Icons.snooze,
              iconColor: Colors.grey,
            ),
            KpiCard(
              title: 'Published Lessons',
              value: publishedLessonsValue,
              icon: Icons.menu_book,
              iconColor: Colors.deepOrange,
            ),
          ],
        );
      },
    );
  }
}
