import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final shaderControlsSelectionProvider = NotifierProvider<ShaderControlsSelectionNotifier, int>(() => ShaderControlsSelectionNotifier());

class ShaderControlsSelectionNotifier extends Notifier<int> {
  static const String _selectedIndexKey = 'selected_shader_config_index';
  
  @override
  int build() {
    _loadSelectedIndex();
    return 0;
  }
  
  Future<void> _loadSelectedIndex() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIndex = prefs.getInt(_selectedIndexKey) ?? 0;
    state = savedIndex;
  }
  
  Future<void> selectConfig(int index) async {
    if (index >= 0) {
      state = index;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_selectedIndexKey, index);
    }
  }
  
  Future<void> addNewConfig() async {
    // Selection will be handled by the caller after adding to datasource
  }
  
  Future<void> deleteConfig(int index, int totalConfigs) async {
    if (totalConfigs <= 1) return; // Prevent deleting last config
    
    if (state == index) {
      // If deleting current config, select previous or next available
      final newIndex = index > 0 ? index - 1 : 0;
      await selectConfig(newIndex);
    } else if (state > index) {
      // If deleting config before current, adjust current index
      await selectConfig(state - 1);
    }
  }
}