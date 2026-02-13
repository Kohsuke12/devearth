import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class GuestIdentityService {
  static const _guestUuidKey = 'devearth_guest_uuid';

  Future<String> getOrCreateGuestUuid() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_guestUuidKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    const uuid = Uuid();
    final generated = uuid.v4();
    await prefs.setString(_guestUuidKey, generated);
    return generated;
  }
}

final guestIdentityServiceProvider = Provider((ref) => GuestIdentityService());

final guestUuidProvider = FutureProvider<String>((ref) async {
  final service = ref.read(guestIdentityServiceProvider);
  return service.getOrCreateGuestUuid();
});
