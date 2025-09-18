import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shader_speedo_test/features/config_management/data/config_local_datasource.dart';
import 'package:shader_speedo_test/features/config_management/domain/models/config_item.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/providers/shader_control_notifier.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/providers/shader_controls_selection_notifier.dart';

final configListProvider = NotifierProvider<ConfigListNotifier, List<ConfigItem>>(() => ConfigListNotifier());

class ConfigListNotifier extends Notifier<List<ConfigItem>> {
  ConfigLocalDatasource get _datasource => ref.read(configDatasourceProvider);
  
  @override
  List<ConfigItem> build() {
    _loadConfigs();
    return [];
  }

  Future<void> _loadConfigs() async {
    final configItems = await _datasource.getConfigItems();
    final selectedIndex = ref.read(shaderControlsSelectionProvider);
    
    // Update active status based on current selection
    final updatedItems = configItems.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      return item.copyWith(isActive: index == selectedIndex);
    }).toList();
    
    state = updatedItems;
  }

  Future<void> refreshConfigs() async {
    await _loadConfigs();
  }
  
  Future<void> selectConfig(int index) async {
    await ref.read(shaderControlsSelectionProvider.notifier).selectConfig(index);
    await _loadConfigs();
  }
  
  Future<void> addNewConfig({String? name}) async {
    await ref.read(shaderControlParameterProvider.notifier).addNewConfig();
    await _loadConfigs();
  }
  
  Future<void> deleteCurrentConfig() async {
    final success = await ref.read(shaderControlParameterProvider.notifier).deleteCurrentConfig();
    if (success) {
      await _loadConfigs();
    }
  }
  
  Future<void> updateConfigName(int index, String newName) async {
    await _datasource.updateConfigName(index, newName);
    await _loadConfigs();
  }
  
  Future<void> copyConfigToClipboard(int index) async {
    final shaderParams = await _datasource.getShaderParameters();
    if (index >= 0 && index < shaderParams.length) {
      final configJson = jsonEncode(shaderParams[index].toJson());
      await Clipboard.setData(ClipboardData(text: configJson));
    }
  }
}