import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/auth/auth_deep_link_listener.dart';
import 'presentation/app.dart';

const _authCallbackScheme = 'hearassist';
const _authCallbackHost = 'auth';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL'] ?? '',
    anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
  );
  if (!kIsWeb) {
    await _handleAuthDeepLink();
  }
  runApp(
    const ProviderScope(
      child: AuthDeepLinkListener(child: HearAssistApp()),
    ),
  );
}

Future<void> _handleAuthDeepLink() async {
  try {
    final appLinks = AppLinks();
    final uri = await appLinks.getInitialLink();
    if (uri != null &&
        uri.scheme == _authCallbackScheme &&
        uri.host == _authCallbackHost) {
      await Supabase.instance.client.auth.getSessionFromUrl(uri);
    }
  } catch (_) {
    // Ignore: link may not contain valid auth tokens (e.g. wrong flow)
  }
}
