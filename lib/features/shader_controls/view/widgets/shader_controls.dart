import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/providers/shader_control_notifier.dart';
import 'package:shader_speedo_test/features/shader_controls/view/widgets/background_selector.dart';
import 'package:shader_speedo_test/features/shader_controls/view/widgets/animation_speed_control.dart';

class ShaderControlPanel extends ConsumerStatefulWidget {
  const ShaderControlPanel({super.key});

  @override
  ConsumerState<ShaderControlPanel> createState() => _ShaderControlPanelState();
}

class _ShaderControlPanelState extends ConsumerState<ShaderControlPanel> {
  bool _isExpanded = true;

  Widget _buildSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    int? divisions,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          Expanded(
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 60,
            child: Text(
              value.toStringAsFixed(2),
              style: TextStyle(
                fontSize: 10,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSliders({
    required String label,
    required Color color,
    required ValueChanged<Color> onChanged,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                width: 20,
                height: 15,
                decoration: BoxDecoration(
                  color: color,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
        _buildSlider(
          label: '  R',
          value: color.r,
          min: 0.0,
          max: 1.0,
          onChanged: (value) {
            onChanged(
              Color.fromRGBO(
                (value * 255).round(),
                color.green,
                color.blue,
                1.0,
              ),
            );
          },
        ),
        _buildSlider(
          label: '  G',
          value: color.g,
          min: 0.0,
          max: 1.0,
          onChanged: (value) {
            onChanged(
              Color.fromRGBO(color.red, (value * 255).round(), color.blue, 1.0),
            );
          },
        ),
        _buildSlider(
          label: '  B',
          value: color.b,
          min: 0.0,
          max: 1.0,
          onChanged: (value) {
            onChanged(
              Color.fromRGBO(
                color.red,
                color.green,
                (value * 255).round(),
                1.0,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildFullControls() {
    final parameters = ref.watch(shaderControlParameterProvider);

    return Column(
      children: [
        Text(
          'Light Shape',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildSlider(
          label: 'Cross Thickness',
          value: parameters.crossSharp,
          min: 20,
          max: 1200,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(crossSharp: value),
                );
          },
        ),
        _buildSlider(
          label: 'Line Height',
          value: parameters.lineHeight,
          min: 0.02,
          max: 0.50,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(lineHeight: value),
                );
          },
        ),
        _buildSlider(
          label: 'Along Falloff',
          value: parameters.alongFalloff,
          min: 0.0,
          max: 3.0,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(alongFalloff: value),
                );
          },
        ),
        _buildSlider(
          label: 'Intensity Gain',
          value: parameters.intensityGain,
          min: 0.01,
          max: 0.20,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(intensityGain: value),
                );
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Material / Brush Grain',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildSlider(
          label: 'Stretch',
          value: parameters.stretch,
          min: 1,
          max: 400,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(stretch: value),
                );
          },
        ),
        _buildSlider(
          label: 'Wood Tiling',
          value: parameters.woodTiling,
          min: 1,
          max: 10,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(woodTiling: value),
                );
          },
        ),
        _buildSlider(
          label: 'Brush Angle',
          value: parameters.brushAngle,
          min: 0,
          max: 3.14159,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(brushAngle: value),
                );
          },
        ),
        _buildSlider(
          label: 'Grain Gamma',
          value: parameters.grainGamma,
          min: 0.6,
          max: 2.0,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(grainGamma: value),
                );
          },
        ),
        _buildSlider(
          label: 'Slope Gain',
          value: parameters.slopeGain,
          min: 0.0,
          max: 1.0,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(slopeGain: value),
                );
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Overall Reflectance & Pop',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildSlider(
          label: 'Steel Reflectance',
          value: parameters.reflectance,
          min: 0.02,
          max: 0.30,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(reflectance: value),
                );
          },
        ),
        _buildSlider(
          label: 'Reveal Gain',
          value: parameters.revealGain,
          min: 0.0,
          max: 8.0,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(revealGain: value),
                );
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Specular',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildSlider(
          label: 'Specular Gain',
          value: parameters.specGain,
          min: 0.0,
          max: 3.0,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(specGain: value),
                );
          },
        ),
        _buildSlider(
          label: 'Specular Power',
          value: parameters.specPower,
          min: 10,
          max: 300,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(specPower: value),
                );
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Color Controls',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildSlider(
          label: 'Tint Amount',
          value: parameters.colorTint,
          min: 0.0,
          max: 1.0,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(colorTint: value),
                );
          },
        ),
        _buildColorSliders(
          label: 'Red (accel+)',
          color: parameters.colorPos,
          onChanged: (color) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(colorPos: color),
                );
          },
        ),
        _buildColorSliders(
          label: 'Blue (accel-)',
          color: parameters.colorNeg,
          onChanged: (color) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(colorNeg: color),
                );
          },
        ),
        const SizedBox(height: 16),
        Text(
          'Paint / Print (London Mask)',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        _buildSlider(
          label: 'Print Gamma',
          value: parameters.printGamma,
          min: 0.8,
          max: 2.4,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(printGamma: value),
                );
          },
        ),
        _buildSlider(
          label: 'Paint Reflect',
          value: parameters.paintReflect,
          min: 0.0,
          max: 0.40,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(paintReflect: value),
                );
          },
        ),
        _buildSlider(
          label: 'Paint Spec Exp',
          value: parameters.paintSpecExp,
          min: 1.0,
          max: 4.0,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(paintSpecExp: value),
                );
          },
        ),
        _buildSlider(
          label: 'Paint Lift',
          value: parameters.paintLift,
          min: 0.0,
          max: 0.10,
          onChanged: (value) {
            ref
                .read(shaderControlParameterProvider.notifier)
                .updateParameters(
                  ref
                      .read(shaderControlParameterProvider)
                      .copyWith(paintLift: value),
                );
          },
        ),
        // Background selector
        const BackgroundSelector(),
        // Animation speed control
        const AnimationSpeedControl(),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 40,
      right: 10,
      child: Container(
        width: 300,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height - 100,
        ),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  Text(
                    'Shader Controls',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),

                  IconButton(
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    icon: Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            if (_isExpanded) ...[
              // Controls
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(8.0),
                  child: _buildFullControls(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
