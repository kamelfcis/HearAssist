import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Handles auth deep links while app is already running.
class AuthDeepLinkListener extends StatefulWidget {
  const AuthDeepLinkListener({required this.child, super.key});

  final Widget child;

  @override
  State<AuthDeepLinkListener> createState() => _AuthDeepLinkListenerState();
}

class _AuthDeepLinkListenerState extends State<AuthDeepLinkListener> {
  StreamSubscription<Uri>? _sub;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _sub = AppLinks().uriLinkStream.listen(_handleLink);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _handleLink(Uri uri) async {
    if (uri.scheme != 'hearassist' || uri.host != 'auth') return;
    try {
      await Supabase.instance.client.auth.getSessionFromUrl(uri);
    } catch (_) {
      // Ignore invalid/expired links.
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
