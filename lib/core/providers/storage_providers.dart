import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../local_storage/local_storage_client.dart';
import '../local_storage/local_storage_client_hive_impl.dart';
import '../local_storage/local_storage_client_shared_prefs_impl.dart';
import '../local_storage/local_storage_client_secure_storage_impl.dart';
// ─── SharedPreferences ────────────────────────────────────────────────────────

/// Deve ser sobrescrito no ProviderScope do main.dart:
///   sharedPreferencesProvider.overrideWithValue(prefs)
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider in ProviderScope.'),
);

/// LocalStorageClient para dados não-sensíveis (SharedPreferences).
final localStorageProvider = Provider<LocalStorageClient>(
  (ref) => LocalStorageClientSharedPrefsImpl(ref.watch(sharedPreferencesProvider)),
);

// ─── Secure Storage ───────────────────────────────────────────────────────────

/// Instância do FlutterSecureStorage com opções por plataforma.
final flutterSecureStorageProvider = Provider<FlutterSecureStorage>(
  (ref) => const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  ),
);

/// LocalStorageClient para dados sensíveis (Keychain/Keystore).
final secureStorageProvider = Provider<LocalStorageClient>(
  (ref) => LocalStorageClientSecureStorageImpl(ref.watch(flutterSecureStorageProvider)),
);

// ─── Hive ─────────────────────────────────────────────────────────────────────

/// Box de String de uso geral — deve ser sobrescrito no ProviderScope do main.dart:
///   hiveBoxProvider.overrideWithValue(box)
final hiveBoxProvider = Provider<Box<String>>(
  (ref) => throw UnimplementedError('Override hiveBoxProvider in ProviderScope.'),
);

/// LocalStorageClient para dados estruturados via Hive (agnóstico ao consumidor).
final hiveStorageProvider = Provider<LocalStorageClient>(
  (ref) => LocalStorageClientHiveImpl(ref.watch(hiveBoxProvider)),
);
