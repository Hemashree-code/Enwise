import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

enum StorageKey {
  accessToken,
  refreshToken,
  siteId,
  userRole,
  userName,
  userId,
  downloadedPdfs, // For storing PDF metadata
}

class LocalStorage {
  factory LocalStorage() => _localStorage;

  LocalStorage._internal();

  static Future<void> init() async {
    await Hive.initFlutter();
    _localStorage._box = await Hive.openBox('enwise_local_box');
  }

  static void put(StorageKey key, dynamic data) {
    _localStorage._box!.put(key.name, data);
  }

  static dynamic get(StorageKey key) {
    try {
      return _localStorage._box!.get(key.name);
    } catch (e) {
      debugPrint(e.toString());
      return null;
    }
  }

  static void delete(StorageKey key) {
    _localStorage._box!.delete(key.name);
  }

  static Future<void> clear() async {
    await _localStorage._box!.deleteFromDisk();
    await init();
  }

  Box? _box;
  static final LocalStorage _localStorage = LocalStorage._internal();
}

