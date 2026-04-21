import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/oddcreator_theme.dart';
import '../../../providers/analytics_provider.dart';
import 'content_list_screen.dart';
import 'widgets/engagement_chart.dart';
import 'widgets/platform_switcher.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _selectedDays = 30;
  String? _selectedPlatform;

  @override
  Widget build(BuildContext context) {
    final analyticsState = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Analytics', style: OddCreatorTypography.displayMedium),
      ),
      body: analyticsState.isLoading && analyticsState.engagementSeries == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Platform switcher ──
                  PlatformSwitcher(
                    selectedPlatform: _selectedPlatform,
                    onChanged: (platform) {
                      setState(() => _selectedPlatform = platform);
                      ref.read(analyticsProvider.notifier).fetchEngagement(days: _selectedDays);
                    },
                  ),
                  const SizedBox(height: 24),

                  Text('Engagement Overview', style: OddCreatorTypography.titleLarge),
                  const SizedBox(height: 4),
                  Text('Track your performance over time.', style: OddCreatorTypography.bodyMedium),
                  const SizedBox(height: 20),

                  // ── Time range selector ──
                  Row(
                    children: [
                      _buildChip(7, '7D'),
                      const SizedBox(width: 8),
                      _buildChip(30, '30D'),
                      const SizedBox(width: 8),
                      _buildChip(90, '90D'),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // ── Chart card ──
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: OddCreatorColors.mintGreen.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(Icons.show_chart_rounded, color: OddCreatorColors.mintGreenDark, size: 18),
                              ),
                              const SizedBox(width: 12),
                              Text('Engagement Trend', style: OddCreatorTypography.titleMedium),
                            ],
                          ),
                          const SizedBox(height: 20),
                          EngagementChart(series: analyticsState.engagementSeries ?? []),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── View content button ──
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ContentListScreen(platformFilter: _selectedPlatform),
                          ),
                        );
                      },
                      icon: const Icon(Icons.grid_view_rounded, size: 18),
                      label: const Text('View All Content'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        side: const BorderSide(color: OddCreatorColors.cardBorder),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildChip(int days, String label) {
    final isActive = _selectedDays == days;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedDays = days);
        ref.read(analyticsProvider.notifier).fetchEngagement(days: days);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? OddCreatorColors.navBar : OddCreatorColors.offWhite,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? OddCreatorColors.navBar : OddCreatorColors.cardBorder,
          ),
        ),
        child: Text(
          label,
          style: OddCreatorTypography.bodyMedium.copyWith(
            color: isActive ? Colors.white : OddCreatorColors.textSecondary,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
