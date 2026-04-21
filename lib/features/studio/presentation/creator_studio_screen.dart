import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'dart:io';

import '../../../core/theme/oddcreator_theme.dart';
import '../../../core/network/dio_client.dart';

class CreatorStudioScreen extends ConsumerStatefulWidget {
  const CreatorStudioScreen({super.key});

  @override
  ConsumerState<CreatorStudioScreen> createState() => _CreatorStudioScreenState();
}

class _CreatorStudioScreenState extends ConsumerState<CreatorStudioScreen> {
  File? _selectedVideo;
  bool _isUploading = false;
  Map<String, dynamic>? _analysisResult;
  
  bool _isGeneratingCaptions = false;
  List<dynamic>? _captions;
  String _selectedPlatform = 'instagram';

  Future<void> _pickVideo() async {
    final result = await FilePicker.pickFiles(
      type: FileType.video,
      allowMultiple: false,
    );

    if (result != null && result.files.single.path != null) {
      setState(() {
        _selectedVideo = File(result.files.single.path!);
        _analysisResult = null;
        _captions = null;
      });
    }
  }

  Future<void> _analyzeVideo() async {
    if (_selectedVideo == null) return;
    
    setState(() => _isUploading = true);
    
    try {
      final formData = FormData.fromMap({
        'video': await MultipartFile.fromFile(
          _selectedVideo!.path,
          filename: _selectedVideo!.path.split('/').last,
        ),
      });

      final response = await dioClient.dio.post(
        '/studio/analyze-video',
        data: formData,
      );

      setState(() {
        _analysisResult = response.data['analysis'];
        _isUploading = false;
      });
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to analyze video: $e')),
        );
      }
    }
  }

  Future<void> _generateCaptions() async {
    if (_analysisResult == null) return;

    setState(() => _isGeneratingCaptions = true);

    try {
      final response = await dioClient.dio.post(
        '/studio/generate-captions',
        data: {
          'analysis': _analysisResult,
          'platform': _selectedPlatform,
        },
      );

      setState(() {
        _captions = response.data['captions'];
        _isGeneratingCaptions = false;
      });
    } catch (e) {
      setState(() => _isGeneratingCaptions = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to generate captions: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Creator Studio', style: OddCreatorTypography.displayMedium),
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Pre-Publish Analyzer', style: OddCreatorTypography.titleLarge),
            const SizedBox(height: 8),
            Text('Upload your video before posting to get actionable AI feedback and auto-generated captions.', style: OddCreatorTypography.bodyMedium),
            const SizedBox(height: 24),

            // ── Upload Box ──
            GestureDetector(
              onTap: _isUploading ? null : _pickVideo,
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: OddCreatorColors.offWhite,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _selectedVideo != null ? OddCreatorColors.mintGreenDark : OddCreatorColors.cardBorder,
                    width: _selectedVideo != null ? 2 : 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _selectedVideo != null ? Icons.check_circle_outline : Icons.cloud_upload_outlined,
                      size: 48,
                      color: _selectedVideo != null ? OddCreatorColors.mintGreenDark : OddCreatorColors.textMuted,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _selectedVideo != null 
                          ? _selectedVideo!.path.split('/').last 
                          : 'Tap to select a video file',
                      style: OddCreatorTypography.bodyMedium.copyWith(
                        fontWeight: _selectedVideo != null ? FontWeight.w600 : FontWeight.w400,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Analyze Button ──
            if (_selectedVideo != null && _analysisResult == null)
              ElevatedButton.icon(
                onPressed: _isUploading ? null : _analyzeVideo,
                icon: _isUploading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.auto_awesome),
                label: Text(_isUploading ? 'Analyzing via Gemini...' : 'Analyze Video'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: OddCreatorColors.navBar,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),

            // ── Analysis Results ──
            if (_analysisResult != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.check_circle, color: OddCreatorColors.mintGreenDark, size: 20),
                          const SizedBox(width: 8),
                          Text('Analysis Complete', style: OddCreatorTypography.titleMedium),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Niche & Platform
                      Row(
                        children: [
                          Expanded(
                            child: _infoBox('Detected Niche', _analysisResult!['detected_niche']?.toString() ?? 'N/A'),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _infoBox('Best Platform', _analysisResult!['recommended_platform']?.toString().replaceAll('_', ' ').toUpperCase() ?? 'N/A'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      Text('Strengths', style: OddCreatorTypography.titleSmall.copyWith(color: OddCreatorColors.mintGreenDark)),
                      const SizedBox(height: 4),
                      ...(_analysisResult!['strengths'] as List? ?? []).map((s) => Text('• $s', style: OddCreatorTypography.bodySmall)),
                      
                      const SizedBox(height: 12),
                      Text('How to Improve', style: OddCreatorTypography.titleSmall.copyWith(color: const Color(0xFFE1306C))),
                      const SizedBox(height: 4),
                      ...(_analysisResult!['improvements'] as List? ?? []).map((i) => Text('• $i', style: OddCreatorTypography.bodySmall)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),
              Text('Generate AI Captions', style: OddCreatorTypography.titleLarge),
              const SizedBox(height: 12),
              
              // Platform selector
              Row(
                children: [
                  _platformChip('instagram', 'Instagram'),
                  const SizedBox(width: 12),
                  _platformChip('youtube', 'YouTube Shorts'),
                ],
              ),
              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: _isGeneratingCaptions ? null : _generateCaptions,
                icon: _isGeneratingCaptions
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.notes),
                label: Text(_isGeneratingCaptions ? 'Writing Captions...' : 'Generate Captions'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: OddCreatorColors.brownTan,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),

              // Captions list
              if (_captions != null) ...[
                const SizedBox(height: 20),
                ...(_captions!).map((cap) => Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: OddCreatorColors.mintGreen.withValues(alpha: 0.1),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: OddCreatorColors.mintGreenDark.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(cap['style']?.toString().toUpperCase() ?? '', style: OddCreatorTypography.bodySmall.copyWith(fontSize: 10, fontWeight: FontWeight.w600, color: OddCreatorColors.mintGreenDark)),
                            ),
                            Text('Engagement: ${cap['estimated_engagement']}', style: OddCreatorTypography.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(cap['caption'] ?? '', style: OddCreatorTypography.bodyMedium),
                        const SizedBox(height: 12),
                        Text((cap['hashtags'] as List? ?? []).map((h) => '#$h').join(' '), style: OddCreatorTypography.bodySmall.copyWith(color: OddCreatorColors.navBar)),
                      ],
                    ),
                  ),
                )),
              ]
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: OddCreatorColors.offWhite,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: OddCreatorTypography.bodySmall),
          const SizedBox(height: 4),
          Text(value, style: OddCreatorTypography.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _platformChip(String id, String label) {
    final isSelected = _selectedPlatform == id;
    return GestureDetector(
      onTap: () => setState(() => _selectedPlatform = id),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? OddCreatorColors.navBar : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? OddCreatorColors.navBar : OddCreatorColors.cardBorder),
        ),
        child: Text(
          label,
          style: OddCreatorTypography.bodySmall.copyWith(
            color: isSelected ? Colors.white : OddCreatorColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
