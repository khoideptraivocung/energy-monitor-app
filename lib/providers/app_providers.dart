import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';
import '../models/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

final firebaseServiceProvider = Provider((ref) => FirebaseService());
final authServiceProvider = Provider((ref) => AuthService());

final pzemStreamProvider = StreamProvider<PzemData>((ref) {
  return ref.watch(firebaseServiceProvider).pzemStream;
});

final controlStreamProvider = StreamProvider<ControlData>((ref) {
  return ref.watch(firebaseServiceProvider).controlStream;
});

final authStateProvider = StreamProvider((ref) {
  return ref.watch(authServiceProvider).userStream;
});

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((ref) async {
  return await SharedPreferences.getInstance();
});

class SettingsNotifier extends Notifier<Map<String, dynamic>> {
  @override
  Map<String, dynamic> build() {
    final prefs = ref.watch(sharedPreferencesProvider).requireValue;
    return {
      'darkMode': prefs.getBool('darkMode') ?? true,
      'pricePerKwh': prefs.getDouble('pricePerKwh') ?? 3000.0,
    };
  }

  void toggleDarkMode(bool value) {
    final prefs = ref.read(sharedPreferencesProvider).requireValue;
    prefs.setBool('darkMode', value);
    state = {...state, 'darkMode': value};
  }

  void setPrice(double price) {
    final prefs = ref.read(sharedPreferencesProvider).requireValue;
    prefs.setDouble('pricePerKwh', price);
    state = {...state, 'pricePerKwh': price};
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, Map<String, dynamic>>(SettingsNotifier.new);
