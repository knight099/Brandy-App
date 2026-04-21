import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../core/theme/oddcreator_theme.dart';
import '../../../core/network/dio_client.dart';
import 'instagram_webview.dart';

class PlatformConnectScreen extends ConsumerStatefulWidget {
  const PlatformConnectScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<PlatformConnectScreen> createState() => _PlatformConnectScreenState();
}

class _PlatformConnectScreenState extends ConsumerState<PlatformConnectScreen> {
  bool isConnectingInstagram = false;
  bool isConnectingYouTube = false;
  bool igConnected = false;
  bool ytConnected = false;

  Future<void> connectToPlatform(String platform) async {
    setState(() {
      if (platform == 'instagram') isConnectingInstagram = true;
      if (platform == 'youtube') isConnectingYouTube = true;
    });

    try {
      if (platform == 'instagram') {
        final response = await dioClient.dio.post('/platforms/instagram/connect');
        final authUrl = response.data['url'];

        final result = await Navigator.of(context).push<AuthResult>(
          MaterialPageRoute(
            fullscreenDialog: true,
            builder: (_) => InstagramAuthWebView(authUrl: authUrl),
          ),
        );

        if (!mounted) return;
        if (result?.success == true) {
          setState(() => igConnected = true);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Instagram connected successfully!')),
          );
        } else if (result?.error != null && result!.error != 'Cancelled') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Connection failed: ${result.error}')),
          );
        }
      } else if (platform == 'youtube') {
        final googleSignIn = GoogleSignIn(
          serverClientId: '47008398696-j53hv84b16s2p4en025nruomf57siemf.apps.googleusercontent.com',
          scopes: [
            'email',
            'profile',
            'https://www.googleapis.com/auth/youtube.readonly',
            'https://www.googleapis.com/auth/yt-analytics.readonly',
          ],
          forceCodeForRefreshToken: true,
        );

        await googleSignIn.signOut();
        final googleUser = await googleSignIn.signIn();

        if (googleUser != null) {
          final token = googleUser.serverAuthCode;
          if (token != null) {
            await dioClient.dio.post('/platforms/youtube/connect-mobile', data: {'code': token});
            if (mounted) {
              setState(() => ytConnected = true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('YouTube connected successfully!')),
              );
            }
          } else {
            throw Exception('Failed to retrieve serverAuthCode.');
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to connect $platform.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          if (platform == 'instagram') isConnectingInstagram = false;
          if (platform == 'youtube') isConnectingYouTube = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Platforms', style: OddCreatorTypography.displayMedium),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connect your social accounts to unlock insights.',
              style: OddCreatorTypography.bodyMedium,
            ),
            const SizedBox(height: 28),

            // ── Instagram ──
            _buildPlatformCard(
              platform: 'instagram',
              name: 'Instagram',
              description: 'Analyze Reels, Stories, and engagement metrics.',
              icon: Icons.camera_alt_outlined,
              accentColor: const Color(0xFFE1306C),
              isConnecting: isConnectingInstagram,
              isConnected: igConnected,
            ),
            const SizedBox(height: 14),

            // ── YouTube ──
            _buildPlatformCard(
              platform: 'youtube',
              name: 'YouTube',
              description: 'Track subscribers, watch time, and video analytics.',
              icon: Icons.play_circle_outline_rounded,
              accentColor: const Color(0xFFFF0000),
              isConnecting: isConnectingYouTube,
              isConnected: ytConnected,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlatformCard({
    required String platform,
    required String name,
    required String description,
    required IconData icon,
    required Color accentColor,
    required bool isConnecting,
    required bool isConnected,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            // ── Icon badge ──
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: accentColor, size: 26),
            ),
            const SizedBox(width: 16),

            // ── Text ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: OddCreatorTypography.titleMedium),
                  const SizedBox(height: 4),
                  Text(description, style: OddCreatorTypography.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // ── Action ──
            if (isConnected)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: OddCreatorColors.mintGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, color: OddCreatorColors.mintGreenDark, size: 16),
                    const SizedBox(width: 6),
                    Text('Linked', style: OddCreatorTypography.bodySmall.copyWith(color: OddCreatorColors.mintGreenDark, fontWeight: FontWeight.w600)),
                  ],
                ),
              )
            else if (isConnecting)
              const SizedBox(
                width: 24, height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            else
              OutlinedButton(
                onPressed: () => connectToPlatform(platform),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  side: const BorderSide(color: OddCreatorColors.cardBorder),
                ),
                child: Text('Connect', style: OddCreatorTypography.bodySmall.copyWith(fontWeight: FontWeight.w600, color: OddCreatorColors.textPrimary)),
              ),
          ],
        ),
      ),
    );
  }
}
