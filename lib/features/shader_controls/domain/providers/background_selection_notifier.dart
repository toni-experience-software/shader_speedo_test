import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/models/background_theme.dart';

final backgroundSelectionProvider = NotifierProvider<BackgroundSelectionNotifier, BackgroundTheme>(() => BackgroundSelectionNotifier());

class BackgroundSelectionNotifier extends Notifier<BackgroundTheme> {
  static const String _selectedBackgroundKey = 'selected_background';
  
  @override
  BackgroundTheme build() {
    _loadSelection();
    return BackgroundTheme.mountains;
  }
  
  Future<void> _loadSelection() async {
    final prefs = await SharedPreferences.getInstance();
    final savedTheme = prefs.getString(_selectedBackgroundKey);
    if (savedTheme != null) {
      final theme = BackgroundTheme.values.firstWhere(
        (t) => t.name == savedTheme,
        orElse: () => BackgroundTheme.mountains,
      );
      state = theme;
    }
  }
  
  Future<void> selectBackground(BackgroundTheme theme) async {
    state = theme;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedBackgroundKey, theme.name);
  }
}