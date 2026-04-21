import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/brandy_theme.dart';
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
        title: Text('AI Insights', style: BrandyTypography.displayMedium),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: BrandyColors.offWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: BrandyColors.cardBorder),
            ),
            child: const Icon(Icons.arrow_back_ios_new, size: 16, color: BrandyColors.textSecondary),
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
                  color: BrandyColors.mintGreen.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const CircularProgressIndicator(strokeWidth: 3),
              ),
              const SizedBox(height: 24),
              Text('Analyzing metrics…', style: BrandyTypography.titleMedium),
              const SizedBox(height: 8),
              Text('Generating optimization insights.', style: BrandyTypography.bodyMedium),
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
                  color: BrandyColors.error.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.error_outline, size: 40, color: BrandyColors.error),
              ),
              const SizedBox(height: 20),
              Text('Something went wrong', style: BrandyTypography.titleLarge),
              const SizedBox(height: 8),
              Text('$err', style: BrandyTypography.bodyMedium, textAlign: TextAlign.center),
            ],
          ),
        ),
        data: (insights) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // ── Header card ──
            Card(
              color: BrandyColors.mintGreen.withOpacity(0.12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: BrandyColors.mintGreenDark.withOpacity(0.2)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: BrandyColors.mintGreenDark.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: BrandyColors.mintGreenDark, size: 22),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Based on your audience interactions, here are ways to improve your next post.',
                        style: BrandyTypography.bodyMedium.copyWith(color: BrandyColors.textPrimary),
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
                            color: BrandyColors.brownTanLight.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: BrandyTypography.titleSmall.copyWith(color: BrandyColors.brownTan),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(insight, style: BrandyTypography.bodyLarge),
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
