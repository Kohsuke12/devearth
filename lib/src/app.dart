import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/env.dart';
import 'core/guest/guest_identity_service.dart';
import 'core/notifications/push_service.dart';
import 'core/supabase/supabase_provider.dart';
import 'features/projects/project_list_page.dart';

class DevEarthApp extends ConsumerStatefulWidget {
  const DevEarthApp({super.key});

  @override
  ConsumerState<DevEarthApp> createState() => _DevEarthAppState();
}

class _DevEarthAppState extends ConsumerState<DevEarthApp> {
  bool _initializedPush = false;

  @override
  Widget build(BuildContext context) {
    if (!_initializedPush) {
      _initializedPush = true;
      Future.microtask(() async {
        final client = ref.read(supabaseClientProvider);
        await PushService().initialize(
          client: client,
          guestUuidFuture: ref.read(guestUuidProvider.future),
        );
      });
    }

    return MaterialApp(
      title: 'devearth',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1565C0)),
      ),
      home: const ProjectListPage(),
      builder: (context, child) {
        if (Env.isSupabaseConfigured) {
          return child ?? const SizedBox.shrink();
        }
        return Stack(
          children: [
            child ?? const SizedBox.shrink(),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Material(
                color: Colors.orange.shade200,
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    'SUPABASE_URL / SUPABASE_ANON_KEY が未設定です。--dart-define で設定してください。',
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
