import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class PushService {
  Future<void> initialize({
    required SupabaseClient? client,
    required Future<String> guestUuidFuture,
  }) async {
    if (client == null) {
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      final guestUuid = await guestUuidFuture;
      if (token != null) {
        await _upsertDeviceToken(client: client, token: token, guestUuid: guestUuid);
      }

      messaging.onTokenRefresh.listen((newToken) async {
        await _upsertDeviceToken(
          client: client,
          token: newToken,
          guestUuid: guestUuid,
        );
      });
    } catch (_) {}
  }

  Future<void> _upsertDeviceToken({
    required SupabaseClient client,
    required String token,
    required String guestUuid,
  }) async {
    final userId = client.auth.currentUser?.id;
    await client.from('device_tokens').upsert({
      'token': token,
      'guest_uuid': guestUuid,
      'user_id': userId,
      'platform': 'mobile',
    });
  }
}
