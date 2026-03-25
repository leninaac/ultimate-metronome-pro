import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ultimate_metronome_pro/core/identify_platform/identify_platform.dart';
import 'package:ultimate_metronome_pro/firebase_options.dart';

class AppDependencies {
  final SharedPreferences sharedPreferences;
  final Box<String> hiveBox;

  const AppDependencies({
    required this.sharedPreferences,
    required this.hiveBox,
  });
}

class AppInitializer {
  AppInitializer._();

  static Future<AppDependencies> initialize() async {
    await _initFirebase();
    final sharedPreferences = await _initSharedPreferences();
    final hiveBox = await _initHive();
    _initPlatform();

    return AppDependencies(
      sharedPreferences: sharedPreferences,
      hiveBox: hiveBox,
    );
  }

  static Future<void> _initFirebase() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  }

  static Future<SharedPreferences> _initSharedPreferences() async {
    return SharedPreferences.getInstance();
  }

  static Future<Box<String>> _initHive() async {
    await Hive.initFlutter();
    return Hive.openBox<String>('app_storage');
  }

  static void _initPlatform() {
    IdentifyPlatform.identifyOperatingSystem();
  }
}