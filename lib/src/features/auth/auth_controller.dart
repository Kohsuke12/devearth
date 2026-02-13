import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_provider.dart';

final authControllerProvider = Provider((ref) {
  final client = ref.watch(supabaseClientProvider);
  return AuthController(client);
});

class AuthController {
  AuthController(this._client);

  final SupabaseClient? _client;

  Future<void> signIn({required String email, required String password}) async {
    _requireClient();
    await _client!.auth.signInWithPassword(email: email, password: password);
  }

  Future<void> signUp({required String email, required String password}) async {
    _requireClient();
    await _client!.auth.signUp(email: email, password: password);
  }

  Future<void> signOut() async {
    _requireClient();
    await _client!.auth.signOut();
  }

  void _requireClient() {
    if (_client == null) {
      throw StateError('Supabase is not configured.');
    }
  }
}
