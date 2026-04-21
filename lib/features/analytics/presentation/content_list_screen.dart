import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/oddcreator_theme.dart';
import '../../../core/network/dio_client.dart';
import 'content_detail_screen.dart';

/// Fetches paginated content list from the backend.
final contentListProvider = FutureProvider.family<Map<String, dynamic>, String?>((ref, platform) async {
  final response = await dioClient.dio.get('/analytics/content', queryParameters: {
    'limit': 50,
    if (platform != null) 'platform': platform,
  });
  return response.data;
});

class ContentListScreen extends ConsumerWidget {
  final String? platformFilter;
  const ContentListScreen({super.key, this.platformFilter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncContent = ref.watch(contentListProvider(platformFilter));

    return Scaffold(
      appBar: AppBar(
        title: Text('Content', style: OddCreatorTypography.displayMedium),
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
      body: asyncContent.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off_outlined, size: 40, color: OddCreatorColors.textMuted),
              const SizedBox(height: 16),
              Text('Failed to load content', style: OddCreatorTypography.titleMedium),
              const SizedBox(height: 8),
              Text('$err', style: OddCreatorTypography.bodySmall, textAlign: TextAlign.center),
            ],
          ),
        ),
        data: (data) {
          final items = data['items'] as List? ?? [];
          if (items.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.video_library_outlined, size: 56, color: OddCreatorColors.textMuted.withValues(alpha: 0.4)),
                  const SizedBox(height: 20),
                  Text('No content synced yet', style: OddCreatorTypography.titleLarge),
                  const SizedBox(height: 8),
                  Text('Connect a platform and sync to see your content here.', style: OddCreatorTypography.bodyMedium, textAlign: TextAlign.center),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = items[index];
              return _ContentCard(item: item);
            },
          );
        },
      ),
    );
  }
}

class _ContentCard extends StatelessWidget {
  final dynamic item;
  const _ContentCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final title = item['title'] ?? 'Untitled';
    final caption = item['caption'] ?? '';
    final type = item['type'] ?? '';
    final thumbnailUrl = item['thumbnail_url'];
    final metrics = item['metrics'];
    final publishedAt = item['published_at'];

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          final contentId = item['id'];
          if (contentId != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ContentDetailScreen(contentId: contentId.toString()),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(14.0),
          child: Row(
            children: [
              // Thumbnail
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 72,
                  height: 72,
                  color: OddCreatorColors.offWhite,
                  child: thumbnailUrl != null
                      ? Image.network(thumbnailUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _placeholderIcon(type))
                      : _placeholderIcon(type),
                ),
              ),
              const SizedBox(width: 14),

              // Text content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Type badge + date
                    Row(
                      children: [
                        _typeBadge(type),
                        const Spacer(),
                        if (publishedAt != null)
                          Text(_formatDate(publishedAt), style: OddCreatorTypography.bodySmall),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: OddCreatorTypography.titleSmall.copyWith(color: OddCreatorColors.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (caption.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        caption,
                        style: OddCreatorTypography.bodySmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    if (metrics != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _metricChip(Icons.visibility_outlined, '${_formatNum(metrics['views'] ?? 0)}'),
                          const SizedBox(width: 12),
                          _metricChip(Icons.favorite_outline, '${_formatNum(metrics['likes'] ?? 0)}'),
                          const SizedBox(width: 12),
                          _metricChip(Icons.chat_bubble_outline, '${_formatNum(metrics['comments'] ?? 0)}'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderIcon(String type) {
    final icon = type.contains('youtube') ? Icons.play_circle_outline : Icons.image_outlined;
    return Center(child: Icon(icon, color: OddCreatorColors.textMuted, size: 28));
  }

  Widget _typeBadge(String type) {
    Color bgColor;
    String label;
    switch (type) {
      case 'reel':
        bgColor = const Color(0xFFE1306C);
        label = 'Reel';
        break;
      case 'image':
        bgColor = const Color(0xFF833AB4);
        label = 'Post';
        break;
      case 'carousel':
        bgColor = const Color(0xFFFD1D1D);
        label = 'Carousel';
        break;
      case 'youtube_video':
        bgColor = const Color(0xFFFF0000);
        label = 'Video';
        break;
      case 'youtube_short':
        bgColor = const Color(0xFFFF0000);
        label = 'Short';
        break;
      default:
        bgColor = OddCreatorColors.brownTan;
        label = type;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: OddCreatorTypography.bodySmall.copyWith(
          color: bgColor,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }

  Widget _metricChip(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, size: 13, color: OddCreatorColors.textMuted),
        const SizedBox(width: 3),
        Text(value, style: OddCreatorTypography.bodySmall.copyWith(fontWeight: FontWeight.w500)),
      ],
    );
  }

  String _formatNum(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toString();
  }

  String _formatDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      final diff = DateTime.now().difference(dt);
      if (diff.inDays > 30) return '${dt.month}/${dt.day}/${dt.year}';
      if (diff.inDays > 0) return '${diff.inDays}d ago';
      if (diff.inHours > 0) return '${diff.inHours}h ago';
      return 'Just now';
    } catch (_) {
      return '';
    }
  }
}
