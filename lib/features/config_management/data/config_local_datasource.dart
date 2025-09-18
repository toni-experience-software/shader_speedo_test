import 'dart:convert';

import 'package:flutter/material.dart';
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
      final defaultConfigs = [
        const ShaderParameters(
          crossSharp: 144.79456018518513,
          lineHeight: 0.20288194444444363,
          alongFalloff: 0.001,
          intensityGain: 0.05082031250000007,
          stretch: 1.0,
          woodTiling: 1.0,
          brushAngle: 0.0,
          grainGamma: 0.6,
          slopeGain: 0.0,
          reflectance: 0.0808449074074073,
          revealGain: 8.0,
          specGain: 1.2994791666666656,
          specPower: 68.42375578703704,
          colorTint: 1.0,
          colorPos: Color(4294914829),
          colorNeg: Color(4282420479),
          printGamma: 1.4,
          paintReflect: 0.0,
          paintSpecExp: 2.2,
          paintLift: 0.0,
          animationSpeed: 3.7000000000000006,
        ),
        const ShaderParameters(
          crossSharp: 1200.0,
          lineHeight: 0.02,
          alongFalloff: 2.524305555555557,
          intensityGain: 0.07769024884259262,
          stretch: 1.0,
          woodTiling: 1.0,
          brushAngle: 3.14159,
          grainGamma: 1.3455729166666663,
          slopeGain: 0.3809317129629625,
          reflectance: 0.1288888888888889,
          revealGain: 7.092592592592589,
          specGain: 3.0,
          specPower: 300.0,
          colorTint: 1.0,
          colorPos: Color(4294904576),
          colorNeg: Color(4282420479),
          printGamma: 0.8,
          paintReflect: 0.4,
          paintSpecExp: 3.0499131944444446,
          paintLift: 0.0,
          animationSpeed: 3.9000000000000004,
        ),
        const ShaderParameters(
          crossSharp: 772.2670717592594,
          lineHeight: 0.5,
          alongFalloff: 1.5056423611111107,
          intensityGain: 0.048057725694444386,
          stretch: 1.0,
          woodTiling: 2.7792968750000004,
          brushAngle: 1.5771581741898146,
          grainGamma: 0.6,
          slopeGain: 0.005135995370369701,
          reflectance: 0.3,
          revealGain: 1.232638888888889,
          specGain: 2.4863281250000004,
          specPower: 200.10271990740756,
          colorTint: 1.0,
          colorPos: Color(4294914829),
          colorNeg: Color(4282420479),
          printGamma: 1.2284722222222213,
          paintReflect: 0.1254050925925924,
          paintSpecExp: 2.6634114583333317,
          paintLift: 0.0,
          animationSpeed: 5.0,
        ),
      ];
      await _saveShaderParameters(defaultConfigs);
      await _ensureMetadataExists();
      return defaultConfigs;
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