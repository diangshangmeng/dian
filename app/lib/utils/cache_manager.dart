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
    print('📦 CacheManager init: 缓存盒已打开，现有 ${_cacheBox.length} 条缓存');
  }

  static Future<void> set(String key, dynamic value, {int? expireSeconds}) async {
    print('💾 CacheManager.set: 开始设置缓存 [$key], 数据类型=${value.runtimeType}, value=$value');
    final item = CacheItem(
      data: value,
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    final jsonToSave = item.toJson();
    print('💾 CacheManager.set: 序列化后JSON=${jsonToSave.runtimeType}, $jsonToSave');
    
    await _cacheBox.put(key, jsonToSave);
    print('✅ CacheManager.set: 保存成功到缓存[$key]');

    if (expireSeconds != null && expireSeconds > 0) {
      await _scheduleCleanup(expireSeconds);
    }
  }

  static Future<dynamic> get(String key, {int? expireSeconds}) async {
    print('📖 CacheManager.get: 开始读取缓存 [$key]');
    final itemJson = _cacheBox.get(key);
    if (itemJson == null) {
      print('❌ CacheManager.get: 缓存[$key] 未找到');
      return null;
    }
    print('📖 CacheManager.get: 读取到原始数据: ${itemJson.runtimeType}, $itemJson');

    final item = CacheItem.fromJson(itemJson);
    print('📖 CacheManager.get: 重建CacheItem成功，data类型: ${item.data.runtimeType}, data=${item.data}');
    
    final effectiveExpire = expireSeconds ?? defaultExpireSeconds;
    final now = DateTime.now().millisecondsSinceEpoch;

    if (now - item.timestamp > effectiveExpire * 1000) {
      print('⚠️ CacheManager.get: 缓存[$key] 已过期，删除');
      await _cacheBox.delete(key);
      return null;
    }

    print('✅ CacheManager.get: 返回缓存数据');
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