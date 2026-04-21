import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/oddcreator_theme.dart';
import '../../../core/network/dio_client.dart';

final brandProfileProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final response = await dioClient.dio.get('/brand/profile');
  return response.data;
});

class BrandProfileScreen extends ConsumerWidget {
  const BrandProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProfile = ref.watch(brandProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Brand Profile', style: OddCreatorTypography.displayMedium),
        actions: [
          IconButton(
            onPressed: () async {
              await dioClient.dio.post('/brand/refresh');
              ref.invalidate(brandProfileProvider);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Brand profile refresh queued!')),
                );
              }
            },
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: OddCreatorColors.offWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: OddCreatorColors.cardBorder),
              ),
              child: const Icon(Icons.refresh_rounded, size: 18, color: OddCreatorColors.textSecondary),
            ),
          ),
          IconButton(
            onPressed: () => context.push('/media-kit'),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: OddCreatorColors.offWhite,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: OddCreatorColors.cardBorder),
              ),
              child: const Icon(Icons.picture_as_pdf_outlined, size: 18, color: OddCreatorColors.mintGreenDark),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: asyncProfile.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error: $err', style: OddCreatorTypography.bodyMedium)),
        data: (data) {
          if (data['exists'] == false) {
            return _buildEmptyState();
          }
          final profile = data['profile'] as Map<String, dynamic>;
          return _buildProfile(profile);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: OddCreatorColors.mintGreen.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person_outline_rounded, size: 48, color: OddCreatorColors.mintGreenDark),
            ),
            const SizedBox(height: 24),
            Text('No Brand Profile Yet', style: OddCreatorTypography.titleLarge),
            const SizedBox(height: 8),
            Text(
              'Connect your platforms and sync content to generate your AI-powered brand identity.',
              style: OddCreatorTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfile(Map<String, dynamic> profile) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        // ── Brand summary card ──
        Card(
          color: OddCreatorColors.mintGreen.withValues(alpha: 0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: OddCreatorColors.mintGreenDark.withValues(alpha: 0.2)),
          ),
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
                        color: OddCreatorColors.mintGreenDark.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.auto_awesome_rounded, color: OddCreatorColors.mintGreenDark, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Text('Brand Identity', style: OddCreatorTypography.titleMedium),
                  ],
                ),
                const SizedBox(height: 14),
                Text(profile['brand_summary'] ?? 'Profile generating...', style: OddCreatorTypography.bodyLarge),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ── Niche + Style ──
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Niche & Style', style: OddCreatorTypography.titleMedium),
                const SizedBox(height: 14),
                _buildLabelValue('Primary Niche', profile['primary_niche'] ?? 'Unknown'),
                const SizedBox(height: 10),
                _buildLabelValue('Content Style', profile['content_style'] ?? 'Unknown'),
                const SizedBox(height: 10),
                _buildLabelValue('Growth', profile['growth_trajectory'] ?? 'New'),
                if ((profile['sub_niches'] as List?)?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: (profile['sub_niches'] as List).map<Widget>((niche) => _buildTag(niche.toString())).toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ── Consistency Score ──
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: OddCreatorColors.brownTanLight.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.speed_rounded, color: OddCreatorColors.brownTan, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Text('Brand Consistency', style: OddCreatorTypography.titleMedium),
                    const Spacer(),
                    Text(
                      '${(profile['brand_consistency_score'] ?? 0).toInt()}%',
                      style: OddCreatorTypography.stat,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: (profile['brand_consistency_score'] ?? 0) / 100,
                    backgroundColor: OddCreatorColors.offWhite,
                    color: OddCreatorColors.mintGreenDark,
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ── Strengths & Weaknesses ──
        Row(
          children: [
            Expanded(child: _buildListCard('Strengths', profile['strengths'] as List? ?? [], OddCreatorColors.mintGreenDark)),
            const SizedBox(width: 12),
            Expanded(child: _buildListCard('Weaknesses', profile['weaknesses'] as List? ?? [], OddCreatorColors.error)),
          ],
        ),
        const SizedBox(height: 16),

        // ── Audience Persona ──
        if (profile['audience_persona'] != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.groups_outlined, color: OddCreatorColors.brownTan, size: 20),
                      const SizedBox(width: 10),
                      Text('Audience Persona', style: OddCreatorTypography.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(profile['audience_persona'], style: OddCreatorTypography.bodyMedium),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),

        // ── Tone ──
        if ((profile['tone_descriptors'] as List?)?.isNotEmpty ?? false)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Voice & Tone', style: OddCreatorTypography.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: (profile['tone_descriptors'] as List).map<Widget>((t) => _buildTag(t.toString())).toList(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildLabelValue(String label, String value) {
    return Row(
      children: [
        Text('$label: ', style: OddCreatorTypography.bodySmall),
        Text(value, style: OddCreatorTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildTag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: OddCreatorColors.offWhite,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: OddCreatorColors.cardBorder),
      ),
      child: Text(text, style: OddCreatorTypography.bodySmall.copyWith(fontWeight: FontWeight.w500)),
    );
  }

  Widget _buildListCard(String title, List items, Color accentColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: OddCreatorTypography.titleSmall.copyWith(color: accentColor)),
            const SizedBox(height: 10),
            ...items.take(4).map((item) => Padding(
              padding: const EdgeInsets.only(bottom: 6.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.circle, size: 6, color: accentColor),
                  const SizedBox(width: 8),
                  Expanded(child: Text(item.toString(), style: OddCreatorTypography.bodySmall)),
                ],
              ),
            )),
            if (items.isEmpty)
              Text('Not yet analyzed', style: OddCreatorTypography.bodySmall),
          ],
        ),
      ),
    );
  }
}
