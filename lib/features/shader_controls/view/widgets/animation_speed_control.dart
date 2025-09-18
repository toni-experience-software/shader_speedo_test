import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/providers/shader_control_notifier.dart';

class AnimationSpeedControl extends ConsumerWidget {
  const AnimationSpeedControl({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parameters = ref.watch(shaderControlParameterProvider);
    
    return Column(
      children: [
        const SizedBox(height: 16),
        Text('Animation', style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
               SizedBox(
                width: 120,
                child: Text(
                  'Speed',
                  style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurface),
                ),
              ),
              Expanded(
                child: Slider(
                  value: parameters.animationSpeed.clamp(0.1, 5.0),
                  min: 0.1,
                  max: 5.0,
                  divisions: 49, // 0.1 step increments
                  onChanged: (value) {
                    ref
                        .read(shaderControlParameterProvider.notifier)
                        .updateParameters(
                          parameters.copyWith(animationSpeed: value),
                        );
                  },
                ),
              ),
              SizedBox(
                width: 60,
                child: Text(
                  '${parameters.animationSpeed.toStringAsFixed(1)}x',
                  style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}