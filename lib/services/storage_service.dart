import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sfx_item.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  static const String _sfxItemsKey = 'sfx_items';

  Future<List<SfxItem>> loadSfxItems() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_sfxItemsKey);

      if (jsonString == null) {
        return [];
      }

      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((json) => SfxItem.fromJson(json)).toList();
    } catch (e) {
      print('Error loading SFX items: $e');
      return [];
    }
  }

  Future<void> saveSfxItems(List<SfxItem> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = items.map((item) => item.toJson()).toList();
      final jsonString = json.encode(jsonList);
      await prefs.setString(_sfxItemsKey, jsonString);
    } catch (e) {
      print('Error saving SFX items: $e');
      rethrow;
    }
  }

  Future<void> addSfxItem(SfxItem item) async {
    final items = await loadSfxItems();
    items.add(item);
    await saveSfxItems(items);
  }

  Future<void> removeSfxItem(String id) async {
    final items = await loadSfxItems();
    items.removeWhere((item) => item.id == id);
    await saveSfxItems(items);
  }

  Future<void> updateSfxItem(SfxItem updatedItem) async {
    final items = await loadSfxItems();
    final index = items.indexWhere((item) => item.id == updatedItem.id);
    if (index != -1) {
      items[index] = updatedItem;
      await saveSfxItems(items);
    }
  }
}
