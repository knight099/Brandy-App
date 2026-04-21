import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../core/theme/oddcreator_theme.dart';

class AuthResult {
  final bool success;
  final String? code;
  final String? error;
  
  AuthResult({required this.success, this.code, this.error});
}

class InstagramAuthWebView extends StatefulWidget {
  final String authUrl;

  const InstagramAuthWebView({super.key, required this.authUrl});

  @override
  State<InstagramAuthWebView> createState() => _InstagramAuthWebViewState();
}

class _InstagramAuthWebViewState extends State<InstagramAuthWebView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    final controller = WebViewController();

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) {
            if (request.url.startsWith('oddcreatorapp://connect/success') || 
                request.url.contains('/callback/')) {
                  
              final uri = Uri.parse(request.url.replaceFirst('oddcreatorapp://connect/success?', 'http://dummy.com/?'));
              final url = Uri.parse(request.url);
              
              String? code = uri.queryParameters['code'] ?? url.queryParameters['code'];
              String? error = uri.queryParameters['error_description'] ?? uri.queryParameters['error'];
              
              if (code != null) {
                 Navigator.pop(context, AuthResult(success: true, code: code));
              } else if (error != null) {
                 Navigator.pop(context, AuthResult(success: false, error: error));
              } else if (request.url.startsWith('oddcreatorapp://connect/success')) {
                 Navigator.pop(context, AuthResult(success: true));
              }
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.authUrl));

    _controller = controller;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Instagram Login', style: OddCreatorTypography.displayMedium),
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: OddCreatorColors.offWhite,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: OddCreatorColors.cardBorder),
            ),
            child: const Icon(Icons.close, size: 18, color: OddCreatorColors.textSecondary),
          ),
          onPressed: () => Navigator.pop(context, AuthResult(success: false, error: 'Cancelled')),
        ),
      ),
      body: SafeArea(
        child: WebViewWidget(controller: _controller),
      ),
    );
  }
}
