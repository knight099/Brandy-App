import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/oddcreator_theme.dart';
import '../../../providers/analytics_provider.dart';
import '../../../providers/auth_provider.dart';
import '../../settings/presentation/settings_screen.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsState = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('OddCreator', style: OddCreatorTypography.displayMedium),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: OddCreatorColors.offWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: OddCreatorColors.cardBorder),
              ),
              child: const Icon(Icons.logout_rounded, size: 20, color: OddCreatorColors.textSecondary),
            ),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: OddCreatorColors.offWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: OddCreatorColors.cardBorder),
              ),
              child: const Icon(Icons.settings_outlined, size: 18, color: OddCreatorColors.textSecondary),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: analyticsState.isLoading && analyticsState.overview == null
          ? const Center(child: CircularProgressIndicator())
          : analyticsState.error != null
              ? _buildErrorState(analyticsState.error!)
              : _buildDashboard(context, analyticsState.overview!),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: OddCreatorColors.error.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.cloud_off_outlined, size: 40, color: OddCreatorColors.error),
          ),
          const SizedBox(height: 20),
          Text('Connection Error', style: OddCreatorTypography.titleLarge),
          const SizedBox(height: 8),
          Text(error, style: OddCreatorTypography.bodyMedium, textAlign: TextAlign.center),
        ],
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, Map<String, dynamic> overview) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        // ── Greeting ──
        Text(
          'Good ${_getGreeting()},',
          style: OddCreatorTypography.bodyMedium,
        ),
        const SizedBox(height: 4),
        Text(
          "Here's your brand health overview.",
          style: OddCreatorTypography.titleLarge,
        ),
        const SizedBox(height: 28),

        // ── Health Score Card ──
        Card(
          child: Padding(
            padding: const EdgeInsets.all(28.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: OddCreatorColors.mintGreen.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.favorite_rounded, color: OddCreatorColors.mintGreenDark, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Text('Brand Health', style: OddCreatorTypography.titleMedium),
                  ],
                ),
                const SizedBox(height: 28),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 140,
                      height: 140,
                      child: CircularProgressIndicator(
                        value: (overview['health_score'] as num) / 100,
                        backgroundColor: OddCreatorColors.offWhite,
                        color: OddCreatorColors.mintGreenDark,
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      children: [
                        Text(
                          '${overview['health_score']}',
                          style: OddCreatorTypography.stat.copyWith(fontSize: 36),
                        ),
                        Text('/ 100', style: OddCreatorTypography.bodySmall),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ── Stats Row ──
        Row(
          children: [
            Expanded(child: _buildStatCard(
              'Audience',
              '${overview['total_audience']}',
              Icons.groups_outlined,
            )),
            const SizedBox(width: 12),
            Expanded(child: _buildStatCard(
              'Content',
              '${overview['total_content']}',
              Icons.video_library_outlined,
            )),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: OddCreatorColors.brownTanLight.withOpacity(0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: OddCreatorColors.brownTan, size: 20),
            ),
            const SizedBox(height: 16),
            Text(value, style: OddCreatorTypography.stat),
            const SizedBox(height: 4),
            Text(title, style: OddCreatorTypography.bodySmall),
          ],
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }
}
