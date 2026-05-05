import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class InAppReaderScreen extends StatefulWidget {
  final String url;
  final String title;

  const InAppReaderScreen({super.key, required this.url, required this.title});

  @override
  State<InAppReaderScreen> createState() => _InAppReaderScreenState();
}

class _InAppReaderScreenState extends State<InAppReaderScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  double _loadingProgress = 0;

  @override
  void initState() {
    super.initState();
    
    final secureUrl = widget.url.replaceFirst('http://', 'https://');

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (int progress) {
            setState(() {
              _loadingProgress = progress / 100;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            debugPrint('WebView hatası: ${error.description}');
          },
        ),
      )
      ..loadRequest(Uri.parse(secureUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_isLoading)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: LinearProgressIndicator(
                value: _loadingProgress,
                backgroundColor: Colors.transparent,
                color: const Color(0xFF6366F1),
                minHeight: 4,
              ),
            ),
          if (_isLoading && _loadingProgress < 0.1)
            const Center(
              child: CircularProgressIndicator(),
            ),
        ],
      ),
    );
  }
}
