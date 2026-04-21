import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/theme/oddcreator_theme.dart';
import '../../../core/network/dio_client.dart';

final mediaKitProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final response = await dioClient.dio.get('/media-kit/');
  return response.data;
});

class MediaKitScreen extends ConsumerWidget {
  const MediaKitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncKit = ref.watch(mediaKitProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Media Kit', style: OddCreatorTypography.displayMedium),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined, color: OddCreatorColors.mintGreenDark),
            onPressed: () {
              final val = ref.read(mediaKitProvider).value;
              if (val != null) {
                _generateAndSharePdf(context, val);
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: asyncKit.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: OddCreatorTypography.bodyMedium)),
        data: (data) => _buildMediaKit(context, data),
      ),
    );
  }

  Widget _buildMediaKit(BuildContext context, Map<String, dynamic> data) {
    final creator = data['creator'] ?? {};
    final stats = data['stats'] ?? {};
    final platforms = data['platforms'] as List? ?? [];
    final brand = data['brand'] ?? {};
    final topContent = data['top_content'] as List? ?? [];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        // ── Header ──
        Center(
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: OddCreatorColors.navBar,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    (creator['name'] ?? 'U').toString().substring(0, 1).toUpperCase(),
                    style: OddCreatorTypography.displayLarge.copyWith(color: Colors.white, fontSize: 32),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(creator['name'] ?? 'Creator', style: OddCreatorTypography.displayLarge),
              const SizedBox(height: 4),
              Text(brand['primary_niche'] ?? 'Content Creator', style: OddCreatorTypography.bodyLarge.copyWith(color: OddCreatorColors.mintGreenDark, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        const SizedBox(height: 32),

        // ── Brand Identity ──
        if (brand['brand_summary'] != null) ...[
          Text('About', style: OddCreatorTypography.titleMedium),
          const SizedBox(height: 12),
          Text(brand['brand_summary'], style: OddCreatorTypography.bodyMedium),
          const SizedBox(height: 24),
        ],

        // ── Big Stats ──
        Row(
          children: [
            _statBox('Total Audience', _fmtNum(stats['total_followers'] ?? 0)),
            const SizedBox(width: 12),
            _statBox('Avg. Engagement', stats['avg_engagement_rate'] ?? '0%'),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _statBox('Avg. Views / Post', _fmtNum(stats['avg_views_per_post'] ?? 0)),
            const SizedBox(width: 12),
            _statBox('Brand Score', '${(brand['consistency_score'] ?? 0).toInt()}/100'),
          ],
        ),
        const SizedBox(height: 32),

        // ── Platforms ──
        Text('Audience Distribution', style: OddCreatorTypography.titleMedium),
        const SizedBox(height: 12),
        ...platforms.map((p) => Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  p['platform'] == 'instagram' ? Icons.camera_alt_outlined : Icons.play_circle_outline,
                  color: OddCreatorColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Text(p['platform'] == 'instagram' ? 'Instagram' : 'YouTube', style: OddCreatorTypography.titleSmall),
                const Spacer(),
                Text(_fmtNum(p['followers'] ?? 0), style: OddCreatorTypography.bodyLarge.copyWith(fontWeight: FontWeight.w700)),
                Text(' followers', style: OddCreatorTypography.bodySmall),
              ],
            ),
          ),
        )),
        const SizedBox(height: 24),

        // ── Audience Persona ──
        if (brand['audience_persona'] != null) ...[
          Text('The Audience', style: OddCreatorTypography.titleMedium),
          const SizedBox(height: 12),
          Card(
            color: OddCreatorColors.brownTanLight.withValues(alpha: 0.2),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(brand['audience_persona'], style: OddCreatorTypography.bodyMedium.copyWith(color: OddCreatorColors.brownTan)),
            ),
          ),
          const SizedBox(height: 24),
        ],

        // ── Top Content ──
        if (topContent.isNotEmpty) ...[
          Text('Top Performing Content', style: OddCreatorTypography.titleMedium),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: topContent.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final item = topContent[index];
                return SizedBox(
                  width: 140,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          height: 140,
                          width: 140,
                          color: OddCreatorColors.offWhite,
                          child: item['thumbnail_url'] != null
                              ? Image.network(item['thumbnail_url'], fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.image))
                              : const Icon(Icons.video_file_outlined),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(item['title'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: OddCreatorTypography.titleSmall),
                      Text('${_fmtNum(item['views'] ?? 0)} views', style: OddCreatorTypography.bodySmall),
                    ],
                  ),
                );
              },
            ),
          ),
        ]
      ],
    );
  }

  Widget _statBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: OddCreatorColors.offWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: OddCreatorColors.cardBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: OddCreatorTypography.displayMedium.copyWith(fontSize: 24)),
            const SizedBox(height: 4),
            Text(label, style: OddCreatorTypography.bodySmall),
          ],
        ),
      ),
    );
  }

  String _fmtNum(int value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toString();
  }

  Future<void> _generateAndSharePdf(BuildContext context, Map<String, dynamic> data) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Header(
                level: 0,
                child: pw.Text('${data['creator']?['name'] ?? 'Creator'} Media Kit', 
                  style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Niche: ${data['brand']?['primary_niche'] ?? ''}'),
              pw.SizedBox(height: 10),
              pw.Text(data['brand']?['brand_summary'] ?? ''),
              pw.SizedBox(height: 30),
              pw.Text('Total Followers: ${_fmtNum(data['stats']?['total_followers'] ?? 0)}'),
              pw.Text('Average Engagement: ${data['stats']?['avg_engagement_rate'] ?? '0%'}'),
              pw.SizedBox(height: 30),
              pw.Text('Audience Persona:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text(data['brand']?['audience_persona'] ?? ''),
            ],
          );
        },
      ),
    );

    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/media_kit.pdf');
      await file.writeAsBytes(await pdf.save());
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Media Kit PDF generated!'),
          action: SnackBarAction(
            label: 'Open',
            onPressed: () => launchUrl(Uri.file(file.path)),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to generate PDF: $e')),
      );
    }
  }
}
