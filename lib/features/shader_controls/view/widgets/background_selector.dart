import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/models/background_theme.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/providers/background_selection_notifier.dart';

class BackgroundSelector extends ConsumerWidget {
  const BackgroundSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedBackground = ref.watch(backgroundSelectionProvider);
    
    return Column(
      children: [
        const SizedBox(height: 16),
        const Text('Background', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 60,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: BackgroundTheme.values.length,
            itemBuilder: (context, index) {
              final theme = BackgroundTheme.values[index];
              final isSelected = theme == selectedBackground;
              
              return Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: GestureDetector(
                  onTap: () {
                    ref.read(backgroundSelectionProvider.notifier).selectBackground(theme);
                  },
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white.withOpacity(0.2) : Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.white30,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(theme.emoji, style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 4),
                        Text(
                          theme.displayName,
                          style: TextStyle(
                            fontSize: 10,
                            color: isSelected ? Colors.white : Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}