import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../app/theme/tokens.dart';
import '../../data/net/source_browser.dart';
import '../../data/net/webview_source_browser.dart';

/// Shows a source's page in a browser so the user can complete its
/// verification. The app only watches for the real page to appear; the check
/// itself is done by the user.
///
/// Pops with `true` once the page is through.
class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key, required this.url, required this.sourceName});

  final String url;
  final String sourceName;

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  late final WebViewController _view;
  double _progress = 0;
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _view = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (mounted) setState(() => _progress = progress / 100);
          },
          onPageFinished: (_) async {
            final page = await readPage(_view);
            if (page.html.isEmpty) return;
            if (!looksLikeChallenge(title: page.title, html: page.html)) {
              _finish();
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  void _finish() {
    if (_closed || !mounted) return;
    _closed = true;
    context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final c = ShelpColors.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Verify with ${widget.sourceName}'),
        actions: [
          TextButton(onPressed: _finish, child: const Text('Done')),
          const SizedBox(width: Gap.s),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: _progress < 1
              ? LinearProgressIndicator(value: _progress, minHeight: 2)
              : const SizedBox(height: 2),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: c.surface,
            padding: const EdgeInsets.symmetric(
              horizontal: Gap.xl,
              vertical: Gap.m,
            ),
            child: Text(
              'Complete the check below. This screen closes by itself when the page opens; if it does not, tap Done.',
              style: text.bodySmall?.copyWith(color: c.muted),
            ),
          ),
          Expanded(child: WebViewWidget(controller: _view)),
        ],
      ),
    );
  }
}
