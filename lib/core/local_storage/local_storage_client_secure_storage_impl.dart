import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'local_storage_client.dart';
import 'local_storage_item.dart';

class LocalStorageClientSecureStorageImpl implements LocalStorageClient {
  final FlutterSecureStorage _storage;

  LocalStorageClientSecureStorageImpl(this._storage);

  @override
  Future<void> writeData(LocalStorageItem newItem) async {
    await _storage.write(key: newItem.key, value: newItem.value);
  }

  @override
  Future<String?> readData(String key) async {
    return _storage.read(key: key);
  }

  @override
  Future<void> deleteData(String key) async {
    await _storage.delete(key: key);
  }

  @override
  Future<bool> containsKeyData(String key) async {
    return _storage.containsKey(key: key);
  }

  @override
  Future<List<LocalStorageItem>> readAllData() async {
    final all = await _storage.readAll();
    return all.entries
        .map((e) => LocalStorageItem(key: e.key, value: e.value))
        .toList();
  }

  @override
  Future<void> clearData() async {
    await _storage.deleteAll();
  }
}