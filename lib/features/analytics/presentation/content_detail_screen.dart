import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/oddcreator_theme.dart';
import '../../../core/network/dio_client.dart';

/// Fetches full content detail with AI analysis from backend.
final contentDetailProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, contentId) async {
  final response = await dioClient.dio.get('/analytics/content/$contentId');
  return response.data;
});

class ContentDetailScreen extends ConsumerWidget {
  final String contentId;
  const ContentDetailScreen({super.key, required this.contentId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDetail = ref.watch(contentDetailProvider(contentId));

    return Scaffold(
      appBar: AppBar(
        title: Text('Content Analysis', style: OddCreatorTypography.displayMedium),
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
      body: asyncDetail.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: OddCreatorTypography.bodyMedium)),
        data: (data) => _buildDetail(context, data),
      ),
    );
  }

  Widget _buildDetail(BuildContext context, Map<String, dynamic> data) {
    final content = data['content'] as Map<String, dynamic>? ?? {};
    final metrics = data['metrics'] as Map<String, dynamic>?;
    final analysis = data['analysis'] as Map<String, dynamic>?;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        // ── Thumbnail + Title ──
        if (content['thumbnail_url'] != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                content['thumbnail_url'],
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: OddCreatorColors.offWhite,
                  child: const Center(child: Icon(Icons.image_outlined, size: 40, color: OddCreatorColors.textMuted)),
                ),
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(content['title'] ?? 'Untitled', style: OddCreatorTypography.titleLarge),
        const SizedBox(height: 6),
        Row(
          children: [
            _typeBadge(content['type'] ?? ''),
            const SizedBox(width: 12),
            if (content['published_at'] != null)
              Text(_formatDate(content['published_at']), style: OddCreatorTypography.bodySmall),
            if (content['duration_seconds'] != null) ...[
              const SizedBox(width: 12),
              Icon(Icons.timer_outlined, size: 14, color: OddCreatorColors.textMuted),
              const SizedBox(width: 4),
              Text(_formatDuration(content['duration_seconds']), style: OddCreatorTypography.bodySmall),
            ],
          ],
        ),
        const SizedBox(height: 24),

        // ── Metrics row ──
        if (metrics != null) ...[
          Row(
            children: [
              _metricCard('Views', _fmtNum(metrics['views'] ?? 0), Icons.visibility_outlined),
              const SizedBox(width: 10),
              _metricCard('Likes', _fmtNum(metrics['likes'] ?? 0), Icons.favorite_outline),
              const SizedBox(width: 10),
              _metricCard('Comments', _fmtNum(metrics['comments'] ?? 0), Icons.chat_bubble_outline),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _metricCard('Shares', _fmtNum(metrics['shares'] ?? 0), Icons.share_outlined),
              const SizedBox(width: 10),
              _metricCard('Saves', _fmtNum(metrics['saves'] ?? 0), Icons.bookmark_outline),
              const SizedBox(width: 10),
              _metricCard('Reach', _fmtNum(metrics['reach'] ?? 0), Icons.public_outlined),
            ],
          ),
          const SizedBox(height: 24),
        ],

        // ── AI Analysis ──
        if (analysis != null) ...[
          _sectionHeader('AI Scores', Icons.auto_awesome_rounded),
          const SizedBox(height: 14),
          _buildScores(analysis['scores'] as Map<String, dynamic>? ?? {}),
          const SizedBox(height: 20),

          // Summary
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Summary', style: OddCreatorTypography.titleMedium),
                  const SizedBox(height: 10),
                  Text(analysis['summary'] ?? 'No summary available.', style: OddCreatorTypography.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Niche + style
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _infoRow('Niche', analysis['detected_niche'] ?? 'Unknown'),
                  const SizedBox(height: 8),
                  _infoRow('Style', analysis['content_style'] ?? 'Unknown'),
                  const SizedBox(height: 8),
                  _infoRow('Sentiment', analysis['sentiment'] ?? 'Neutral'),
                  const SizedBox(height: 8),
                  _infoRow('CTA Present', (analysis['cta_present'] ?? false) ? 'Yes ✅' : 'No ❌'),
                  if ((analysis['detected_topics'] as List?)?.isNotEmpty ?? false) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: (analysis['detected_topics'] as List).map<Widget>((t) => _tag(t.toString())).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Improvements
          if ((analysis['improvement_suggestions'] as List?)?.isNotEmpty ?? false) ...[
            _sectionHeader('How to Improve', Icons.lightbulb_outline),
            const SizedBox(height: 14),
            ...(analysis['improvement_suggestions'] as List).asMap().entries.map((entry) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: OddCreatorColors.mintGreen.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Center(
                            child: Text(
                              '${entry.key + 1}',
                              style: OddCreatorTypography.bodySmall.copyWith(fontWeight: FontWeight.w700, color: OddCreatorColors.mintGreenDark),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: Text(entry.value.toString(), style: OddCreatorTypography.bodyMedium)),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ] else ...[
          // No analysis yet
          Card(
            color: OddCreatorColors.offWhite,
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Column(
                children: [
                  Icon(Icons.analytics_outlined, size: 40, color: OddCreatorColors.textMuted.withValues(alpha: 0.5)),
                  const SizedBox(height: 16),
                  Text('AI analysis not available yet', style: OddCreatorTypography.titleMedium),
                  const SizedBox(height: 8),
                  Text('Sync your content to trigger AI analysis.', style: OddCreatorTypography.bodySmall, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ],

        // ── Caption ──
        if (content['caption'] != null && content['caption'].toString().isNotEmpty) ...[
          const SizedBox(height: 20),
          _sectionHeader('Caption', Icons.notes_outlined),
          const SizedBox(height: 10),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18.0),
              child: Text(content['caption'], style: OddCreatorTypography.bodyMedium),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildScores(Map<String, dynamic> scores) {
    final items = [
      ('Hook', scores['hook'] ?? 0, const Color(0xFFE1306C)),
      ('Content', scores['content'] ?? 0, const Color(0xFF3B82F6)),
      ('Visual', scores['visual'] ?? 0, const Color(0xFF8B5CF6)),
      ('Pacing', scores['pacing'] ?? 0, const Color(0xFFF59E0B)),
      ('CTA', scores['cta'] ?? 0, OddCreatorColors.mintGreenDark),
    ];

    return Row(
      children: items.map((item) {
        final (label, score, color) = item;
        final s = (score is num) ? score.toDouble() : 0.0;
        return Expanded(
          child: Column(
            children: [
              SizedBox(
                width: 48,
                height: 48,
                child: Stack(
                  children: [
                    CircularProgressIndicator(
                      value: s / 10,
                      strokeWidth: 4,
                      backgroundColor: OddCreatorColors.offWhite,
                      color: color,
                    ),
                    Center(
                      child: Text(
                        s.toStringAsFixed(1),
                        style: OddCreatorTypography.bodySmall.copyWith(fontWeight: FontWeight.w700, fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(label, style: OddCreatorTypography.bodySmall.copyWith(fontSize: 10)),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _metricCard(String label, String value, IconData icon) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
          child: Column(
            children: [
              Icon(icon, size: 18, color: OddCreatorColors.textMuted),
              const SizedBox(height: 6),
              Text(value, style: OddCreatorTypography.titleMedium.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 2),
              Text(label, style: OddCreatorTypography.bodySmall.copyWith(fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: OddCreatorColors.mintGreen.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: OddCreatorColors.mintGreenDark, size: 18),
        ),
        const SizedBox(width: 12),
        Text(title, style: OddCreatorTypography.titleLarge),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        Text('$label: ', style: OddCreatorTypography.bodySmall),
        Flexible(child: Text(value, style: OddCreatorTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600))),
      ],
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: OddCreatorColors.offWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: OddCreatorColors.cardBorder),
      ),
      child: Text(text, style: OddCreatorTypography.bodySmall.copyWith(fontWeight: FontWeight.w500)),
    );
  }

  Widget _typeBadge(String type) {
    Color bgColor;
    String label;
    switch (type) {
      case 'reel': bgColor = const Color(0xFFE1306C); label = 'Reel'; break;
      case 'image': bgColor = const Color(0xFF833AB4); label = 'Post'; break;
      case 'carousel': bgColor = const Color(0xFFFD1D1D); label = 'Carousel'; break;
      case 'youtube_video': bgColor = const Color(0xFFFF0000); label = 'Video'; break;
      case 'youtube_short': bgColor = const Color(0xFFFF0000); label = 'Short'; break;
      default: bgColor = OddCreatorColors.brownTan; label = type;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bgColor.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(6)),
      child: Text(label, style: OddCreatorTypography.bodySmall.copyWith(color: bgColor, fontWeight: FontWeight.w600, fontSize: 10)),
    );
  }

  String _fmtNum(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toString();
  }

  String _formatDate(String iso) {
    try {
      final dt = DateTime.parse(iso);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '';
    }
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m}m ${s}s';
  }
}
