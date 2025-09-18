
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shader_speedo_test/features/config_management/data/config_local_datasource.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/models/shader_parameters.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/providers/shader_controls_selection_notifier.dart';

final configDatasourceProvider = Provider<ConfigLocalDatasource>((ref) => ConfigLocalDatasource());

final shaderControlParameterProvider = NotifierProvider<ShaderControlNotifier, ShaderParameters>(() => ShaderControlNotifier());

class ShaderControlNotifier extends Notifier<ShaderParameters> {
  ConfigLocalDatasource get _datasource => ref.read(configDatasourceProvider);
  
  @override
  ShaderParameters build() {
    final selectedIndex = ref.watch(shaderControlsSelectionProvider);
    _loadConfig(selectedIndex);
    return const ShaderParameters();
  }

  Future<void> _loadConfig(int index) async {
    final configs = await _datasource.getShaderParameters();
    if (index < configs.length) {
      state = configs[index];
    }
  }

  Future<void> updateParameters(ShaderParameters newParameters) async {
    state = newParameters;
    final selectedIndex = ref.read(shaderControlsSelectionProvider);
    await _datasource.updateConfig(selectedIndex, newParameters);
  }
  
  Future<void> addNewConfig([ShaderParameters? config]) async {
    final newConfig = config ?? const ShaderParameters();
    await _datasource.addConfig(newConfig);
    
    final configs = await _datasource.getShaderParameters();
    final newIndex = configs.length - 1;
    await ref.read(shaderControlsSelectionProvider.notifier).selectConfig(newIndex);
  }
  
  Future<bool> deleteCurrentConfig() async {
    final configs = await _datasource.getShaderParameters();
    final selectedIndex = ref.read(shaderControlsSelectionProvider);
    
    await ref.read(shaderControlsSelectionProvider.notifier).deleteConfig(selectedIndex, configs.length);
    return await _datasource.deleteConfig(selectedIndex);
  }
}