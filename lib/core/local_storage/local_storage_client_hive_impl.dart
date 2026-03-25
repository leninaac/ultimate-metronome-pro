import 'package:hive_flutter/hive_flutter.dart';
import 'local_storage_client.dart';
import 'local_storage_item.dart';

class LocalStorageClientHiveImpl implements LocalStorageClient {
  final Box<String> _box;

  LocalStorageClientHiveImpl(this._box);

  @override
  Future<void> writeData(LocalStorageItem newItem) async {
    await _box.put(newItem.key, newItem.value);
  }

  @override
  Future<String?> readData(String key) async {
    return _box.get(key);
  }

  @override
  Future<void> deleteData(String key) async {
    await _box.delete(key);
  }

  @override
  Future<bool> containsKeyData(String key) async {
    return _box.containsKey(key);
  }

  @override
  Future<List<LocalStorageItem>> readAllData() async {
    return _box.keys
        .map((k) => LocalStorageItem(key: k.toString(), value: _box.get(k) ?? ''))
        .toList();
  }

  @override
  Future<void> clearData() async {
    await _box.clear();
  }
}