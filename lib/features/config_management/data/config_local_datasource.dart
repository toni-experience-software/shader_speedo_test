import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shader_speedo_test/features/config_management/domain/models/config_item.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/models/shader_parameters.dart';

class ConfigLocalDatasource {
  static const String _configsKey = 'shader_configs';
  static const String _configMetadataKey = 'config_metadata';
  
  Future<List<ShaderParameters>> getShaderParameters() async {
    final prefs = await SharedPreferences.getInstance();
    final configsJson = prefs.getStringList(_configsKey) ?? [];
    
    if (configsJson.isEmpty) {
      final defaultConfig = const ShaderParameters();
      await _saveShaderParameters([defaultConfig]);
      await _ensureMetadataExists();
      return [defaultConfig];
    }
    
    return configsJson
        .map((json) => ShaderParameters.fromJson(jsonDecode(json)))
        .toList();
  }
  
  Future<List<ConfigItem>> getConfigItems() async {
    final prefs = await SharedPreferences.getInstance();
    final metadataJson = prefs.getStringList(_configMetadataKey);
    final shaderParams = await getShaderParameters();
    
    if (metadataJson == null || metadataJson.length != shaderParams.length) {
      await _ensureMetadataExists();
      return await getConfigItems(); // Recursive call after ensuring metadata
    }
    
    return metadataJson
        .map((json) => ConfigItem.fromJson(jsonDecode(json)))
        .toList();
  }
  
  Future<void> _saveShaderParameters(List<ShaderParameters> configs) async {
    final prefs = await SharedPreferences.getInstance();
    final configsJson = configs
        .map((config) => jsonEncode(config.toJson()))
        .toList();
    await prefs.setStringList(_configsKey, configsJson);
  }
  
  Future<void> _saveConfigItems(List<ConfigItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final itemsJson = items
        .map((item) => jsonEncode(item.toJson()))
        .toList();
    await prefs.setStringList(_configMetadataKey, itemsJson);
  }
  
  Future<void> _ensureMetadataExists() async {
    final shaderParams = await getShaderParameters();
    final existingItems = await _getConfigItemsRaw();
    
    // Generate metadata for configs that don't have it
    final items = <ConfigItem>[];
    for (int i = 0; i < shaderParams.length; i++) {
      if (i < existingItems.length) {
        items.add(existingItems[i]);
      } else {
        items.add(ConfigItem(
          id: 'config_$i',
          name: 'Config ${i + 1}',
          createdAt: DateTime.now().subtract(Duration(minutes: i)),
        ));
      }
    }
    
    await _saveConfigItems(items);
  }
  
  Future<List<ConfigItem>> _getConfigItemsRaw() async {
    final prefs = await SharedPreferences.getInstance();
    final metadataJson = prefs.getStringList(_configMetadataKey) ?? [];
    
    return metadataJson
        .map((json) => ConfigItem.fromJson(jsonDecode(json)))
        .toList();
  }
  
  Future<void> updateConfig(int index, ShaderParameters config) async {
    final configs = await getShaderParameters();
    if (index >= 0 && index < configs.length) {
      configs[index] = config;
      await _saveShaderParameters(configs);
    }
  }
  
  Future<void> addConfig(ShaderParameters config, {String? name}) async {
    final configs = await getShaderParameters();
    final items = await getConfigItems();
    
    configs.add(config);
    items.add(ConfigItem(
      id: 'config_${configs.length - 1}',
      name: name ?? 'Config ${configs.length}',
      createdAt: DateTime.now(),
    ));
    
    await _saveShaderParameters(configs);
    await _saveConfigItems(items);
  }
  
  Future<bool> deleteConfig(int index) async {
    final configs = await getShaderParameters();
    final items = await getConfigItems();
    
    if (configs.length <= 1) return false; // Prevent deleting last config
    if (index >= 0 && index < configs.length && index < items.length) {
      configs.removeAt(index);
      items.removeAt(index);
      
      // Update IDs for remaining items
      for (int i = 0; i < items.length; i++) {
        items[i] = items[i].copyWith(id: 'config_$i');
      }
      
      await _saveShaderParameters(configs);
      await _saveConfigItems(items);
      return true;
    }
    return false;
  }
  
  Future<void> updateConfigName(int index, String newName) async {
    final items = await getConfigItems();
    if (index >= 0 && index < items.length) {
      items[index] = items[index].copyWith(name: newName);
      await _saveConfigItems(items);
    }
  }
}