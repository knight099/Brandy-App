import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/brandy_theme.dart';
import '../../../core/network/dio_client.dart';

final recommendationsProvider = FutureProvider.family<Map<String, dynamic>, String?>((ref, category) async {
  final response = await dioClient.dio.get('/recommendations/', queryParameters: {
    'limit': 50,
    if (category != null) 'category': category,
  });
  return response.data;
});

class RecommendationFeedScreen extends ConsumerStatefulWidget {
  const RecommendationFeedScreen({super.key});

  @override
  ConsumerState<RecommendationFeedScreen> createState() => _RecommendationFeedScreenState();
}

class _RecommendationFeedScreenState extends ConsumerState<RecommendationFeedScreen> {
  String? _selectedCategory;

  static const _categories = [
    (null, 'All', Icons.auto_awesome_outlined),
    ('hook', 'Hooks', Icons.anchor_outlined),
    ('content_idea', 'Ideas', Icons.lightbulb_outline),
    ('posting_time', 'Timing', Icons.schedule_outlined),
    ('engagement_tactic', 'Growth', Icons.trending_up_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final asyncRecs = ref.watch(recommendationsProvider(_selectedCategory));

    return Scaffold(
      appBar: AppBar(
        title: Text('AI Insights', style: BrandyTypography.displayMedium),
        actions: [
          IconButton(
            onPressed: () async {
              await dioClient.dio.post('/recommendations/generate');
              ref.invalidate(recommendationsProvider(_selectedCategory));
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Generating fresh recommendations…')),
                );
              }
            },
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: BrandyColors.offWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: BrandyColors.cardBorder),
              ),
              child: const Icon(Icons.auto_fix_high_rounded, size: 18, color: BrandyColors.textSecondary),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          // ── Category chips ──
          SizedBox(
            height: 50,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final (cat, label, icon) = _categories[index];
                final isActive = _selectedCategory == cat;
                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedCategory = cat);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: isActive ? BrandyColors.navBar : BrandyColors.offWhite,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: isActive ? BrandyColors.navBar : BrandyColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, size: 16, color: isActive ? Colors.white : BrandyColors.textSecondary),
                        const SizedBox(width: 6),
                        Text(
                          label,
                          style: BrandyTypography.bodySmall.copyWith(
                            color: isActive ? Colors.white : BrandyColors.textSecondary,
                            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // ── Recommendation cards ──
          Expanded(
            child: asyncRecs.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(child: Text('Error: $err', style: BrandyTypography.bodyMedium)),
              data: (data) {
                final items = data['items'] as List? ?? [];
                if (items.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.auto_awesome_outlined, size: 48, color: BrandyColors.textMuted.withValues(alpha: 0.4)),
                        const SizedBox(height: 20),
                        Text('No recommendations yet', style: BrandyTypography.titleLarge),
                        const SizedBox(height: 8),
                        Text('Sync content to generate AI insights.', style: BrandyTypography.bodyMedium),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) => _RecommendationCard(
                    item: items[index],
                    onFeedback: (id, feedback) async {
                      await dioClient.dio.post('/recommendations/$id/feedback', queryParameters: {'feedback': feedback});
                      ref.invalidate(recommendationsProvider(_selectedCategory));
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final Map<String, dynamic> item;
  final Future<void> Function(String id, String feedback) onFeedback;

  const _RecommendationCard({required this.item, required this.onFeedback});

  @override
  Widget build(BuildContext context) {
    final category = item['category'] ?? '';
    final priority = item['priority'] ?? 'medium';
    final feedback = item['feedback'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              children: [
                _categoryIcon(category),
                const SizedBox(width: 12),
                Expanded(child: Text(item['title'] ?? '', style: BrandyTypography.titleMedium)),
                _priorityBadge(priority),
              ],
            ),
            const SizedBox(height: 12),
            Text(item['description'] ?? '', style: BrandyTypography.bodyMedium),
            const SizedBox(height: 14),

            // Actions
            Row(
              children: [
                // Copy button (for hooks)
                if (category == 'hook')
                  _actionButton(
                    Icons.copy_outlined,
                    'Copy',
                    () {
                      Clipboard.setData(ClipboardData(text: item['title'] ?? ''));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Hook copied!')),
                      );
                    },
                  ),
                const Spacer(),
                // Feedback buttons
                if (feedback == null) ...[
                  _actionButton(
                    Icons.thumb_up_outlined,
                    'Helpful',
                    () => onFeedback(item['id'], 'helpful'),
                  ),
                  const SizedBox(width: 8),
                  _actionButton(
                    Icons.thumb_down_outlined,
                    'Not helpful',
                    () => onFeedback(item['id'], 'not_helpful'),
                  ),
                ] else ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: BrandyColors.offWhite,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      feedback == 'helpful' ? '👍 Helpful' : '👎 Not helpful',
                      style: BrandyTypography.bodySmall,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryIcon(String category) {
    IconData icon;
    Color color;
    switch (category) {
      case 'hook':
        icon = Icons.anchor_outlined;
        color = const Color(0xFFE1306C);
        break;
      case 'content_idea':
        icon = Icons.lightbulb_outline;
        color = const Color(0xFFF59E0B);
        break;
      case 'posting_time':
        icon = Icons.schedule_outlined;
        color = const Color(0xFF3B82F6);
        break;
      case 'engagement_tactic':
        icon = Icons.trending_up_outlined;
        color = BrandyColors.mintGreenDark;
        break;
      default:
        icon = Icons.auto_awesome_outlined;
        color = BrandyColors.brownTan;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: color, size: 18),
    );
  }

  Widget _priorityBadge(String priority) {
    Color color;
    switch (priority) {
      case 'high':
        color = BrandyColors.error;
        break;
      case 'medium':
        color = const Color(0xFFF59E0B);
        break;
      default:
        color = BrandyColors.textMuted;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        priority.toUpperCase(),
        style: BrandyTypography.bodySmall.copyWith(color: color, fontWeight: FontWeight.w600, fontSize: 10),
      ),
    );
  }

  Widget _actionButton(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: BrandyColors.offWhite,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: BrandyColors.cardBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: BrandyColors.textSecondary),
            const SizedBox(width: 4),
            Text(label, style: BrandyTypography.bodySmall.copyWith(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
