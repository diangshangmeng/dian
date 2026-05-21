import 'package:hive/hive.dart';

class CacheItem {
  final dynamic data;
  final int timestamp;

  CacheItem({
    required this.data,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'data': data,
      'timestamp': timestamp,
    };
  }

  factory CacheItem.fromJson(Map<String, dynamic> json) {
    return CacheItem(
      data: json['data'],
      timestamp: json['timestamp'] ?? 0,
    );
  }
}

class CacheManager {
  static late Box _cacheBox;

  static const int defaultExpireSeconds = 600;

  static Future<void> init() async {
    _cacheBox = await Hive.openBox('cache');
  }

  static Future<void> set(String key, dynamic value, {int? expireSeconds}) async {
    final item = CacheItem(
      data: value,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    await _cacheBox.put(key, item.toJson());

    if (expireSeconds != null && expireSeconds > 0) {
      await _scheduleCleanup(expireSeconds);
    }
  }

  static Future<dynamic> get(String key, {int? expireSeconds}) async {
    final itemJson = _cacheBox.get(key);
    if (itemJson == null) {
      return null;
    }

    final item = CacheItem.fromJson(itemJson);
    final effectiveExpire = expireSeconds ?? defaultExpireSeconds;
    final now = DateTime.now().millisecondsSinceEpoch;

    if (now - item.timestamp > effectiveExpire * 1000) {
      await _cacheBox.delete(key);
      return null;
    }

    return item.data;
  }

  static Future<void> remove(String key) async {
    await _cacheBox.delete(key);
  }

  static Future<void> clear() async {
    await _cacheBox.clear();
  }

  static Future<void> _scheduleCleanup(int expireSeconds) async {
    await Future.delayed(Duration(seconds: expireSeconds + 60), () async {
      await cleanExpired();
    });
  }

  static Future<void> cleanExpired({int? expireSeconds}) async {
    final effectiveExpire = expireSeconds ?? defaultExpireSeconds;
    final now = DateTime.now().millisecondsSinceEpoch;

    for (var key in _cacheBox.keys) {
      final itemJson = _cacheBox.get(key);
      if (itemJson != null) {
        final item = CacheItem.fromJson(itemJson);
        if (now - item.timestamp > effectiveExpire * 1000) {
          await _cacheBox.delete(key);
        }
      }
    }
  }

  static Future<void> syncWithApi(String key, Future<dynamic> Function() apiCall,
      {int? expireSeconds}) async {
    final cachedData = await get(key, expireSeconds: expireSeconds);
    
    if (cachedData != null) {
      try {
        final newData = await apiCall();
        await set(key, newData, expireSeconds: expireSeconds);
      } catch (e) {
        return cachedData;
      }
    }
    
    return await apiCall();
  }

  static int getCacheSize() {
    return _cacheBox.length;
  }

  static List<String> getKeys() {
    return List<String>.from(_cacheBox.keys);
  }
}