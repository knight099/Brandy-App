import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/oddcreator_theme.dart';
import '../../../core/network/dio_client.dart';

// Independent FutureProvider querying our AI endpoint
final aiInsightsProvider = FutureProvider.family<List<String>, String>((ref, contentId) async {
  try {
    final response = await dioClient.dio.get('/insights/$contentId');
    final List<dynamic> rawList = response.data['ai_insights'];
    return rawList.map((e) => e.toString()).toList();
  } catch (e) {
    throw Exception('Failed to load AI Insights');
  }
});

class ContentOptimizationScreen extends ConsumerWidget {
  final String contentId;
  const ContentOptimizationScreen({Key? key, required this.contentId}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncInsights = ref.watch(aiInsightsProvider(contentId));

    return Scaffold(
      appBar: AppBar(
        title: Text('AI Insights', style: OddCreatorTypography.displayMedium),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: OddCreatorColors.offWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: OddCreatorColors.cardBorder),
            ),
            child: const Icon(Icons.arrow_back_ios_new, size: 16, color: OddCreatorColors.textSecondary),
          ),
        ),
      ),
      body: asyncInsights.when(
        loading: () => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: OddCreatorColors.mintGreen.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(height: 24),
              Text('Analyzing metrics…', style: OddCreatorTypography.titleMedium),
              const SizedBox(height: 8),
              Text('Generating optimization insights.', style: OddCreatorTypography.bodyMedium),
            ],
          ),
        ),
        error: (err, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: OddCreatorColors.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.error_outline, size: 40, color: OddCreatorColors.error),
              ),
              const SizedBox(height: 20),
              Text('Something went wrong', style: OddCreatorTypography.titleLarge),
              const SizedBox(height: 8),
              Text('$err', style: OddCreatorTypography.bodyMedium, textAlign: TextAlign.center),
            ],
          ),
        ),
        data: (insights) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // ── Header card ──
            Card(
              color: OddCreatorColors.mintGreen.withOpacity(0.12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: OddCreatorColors.mintGreenDark.withOpacity(0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: OddCreatorColors.mintGreenDark.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: OddCreatorColors.mintGreenDark, size: 22),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Based on your audience interactions, here are ways to improve your next post.',
                        style: OddCreatorTypography.bodyMedium.copyWith(color: OddCreatorColors.textPrimary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Insight cards ──
            ...insights.asMap().entries.map((entry) {
              final index = entry.key;
              final insight = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: OddCreatorColors.brownTanLight.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: OddCreatorTypography.titleSmall.copyWith(color: OddCreatorColors.brownTan),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(insight, style: OddCreatorTypography.bodyLarge),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
