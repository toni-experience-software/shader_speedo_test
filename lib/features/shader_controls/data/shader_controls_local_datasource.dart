import 'dart:convert';
import 'package:shader_speedo_test/features/shader_controls/domain/models/shader_parameters.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShaderControlsLocalDatasource {
  static const String _configsKey = 'shader_configs';
  
  Future<List<ShaderParameters>> getConfigs() async {
    final prefs = await SharedPreferences.getInstance();
    final configsJson = prefs.getStringList(_configsKey) ?? [];
    
    if (configsJson.isEmpty) {
      final defaultConfig = const ShaderParameters();
      await saveConfigs([defaultConfig]);
      return [defaultConfig];
    }
    
    return configsJson
        .map((json) => ShaderParameters.fromJson(jsonDecode(json)))
        .toList();
  }
  
  Future<void> saveConfigs(List<ShaderParameters> configs) async {
    final prefs = await SharedPreferences.getInstance();
    final configsJson = configs
        .map((config) => jsonEncode(config.toJson()))
        .toList();
    await prefs.setStringList(_configsKey, configsJson);
  }
  
  Future<void> updateConfig(int index, ShaderParameters config) async {
    final configs = await getConfigs();
    if (index >= 0 && index < configs.length) {
      configs[index] = config;
      await saveConfigs(configs);
    }
  }
  
  Future<void> addConfig(ShaderParameters config) async {
    final configs = await getConfigs();
    configs.add(config);
    await saveConfigs(configs);
  }
  
  Future<bool> deleteConfig(int index) async {
    final configs = await getConfigs();
    if (configs.length <= 1) return false; // Prevent deleting last config
    if (index >= 0 && index < configs.length) {
      configs.removeAt(index);
      await saveConfigs(configs);
      return true;
    }
    return false;
  }
}