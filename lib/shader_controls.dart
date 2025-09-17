import 'package:flutter/material.dart';

class ShaderParameters {
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ShaderParameters &&
        other.crossSharp == crossSharp &&
        other.lineHeight == lineHeight &&
        other.alongFalloff == alongFalloff &&
        other.intensityGain == intensityGain &&
        other.stretch == stretch &&
        other.woodTiling == woodTiling &&
        other.brushAngle == brushAngle &&
        other.grainGamma == grainGamma &&
        other.slopeGain == slopeGain &&
        other.reflectance == reflectance &&
        other.revealGain == revealGain &&
        other.specGain == specGain &&
        other.specPower == specPower &&
        other.colorTint == colorTint &&
        other.colorPos == colorPos &&
        other.colorNeg == colorNeg &&
        other.printGamma == printGamma &&
        other.paintReflect == paintReflect &&
        other.paintSpecExp == paintSpecExp &&
        other.paintLift == paintLift;
  }

  @override
  int get hashCode => Object.hashAll([
        crossSharp,
        lineHeight,
        alongFalloff,
        intensityGain,
        stretch,
        woodTiling,
        brushAngle,
        grainGamma,
        slopeGain,
        reflectance,
        revealGain,
        specGain,
        specPower,
        colorTint,
        colorPos,
        colorNeg,
        printGamma,
        paintReflect,
        paintSpecExp,
        paintLift,
      ]);
  // Light shape
  double crossSharp = 200.0;
  double lineHeight = 0.10;
  double alongFalloff = 0.0;
  double intensityGain = 0.06;

  // Material / brush grain
  double stretch = 200.0;
  double woodTiling = 5.0;
  double brushAngle = 1.50;
  double grainGamma = 1.0;
  double slopeGain = 0.45;

  // Overall reflectance & "pop"
  double reflectance = 0.14;
  double revealGain = 5.2;

  // Specular
  double specGain = 0.2;
  double specPower = 100.0;

  // Color controls
  double colorTint = 1.0;
  Color colorPos = const Color.fromRGBO(255, 51, 13, 1.0); // (1.0, 0.20, 0.05)
  Color colorNeg = const Color.fromRGBO(64, 140, 255, 1.0); // (0.25, 0.55, 1.0)

  // Paint / print (London mask)
  double printGamma = 1.4;
  double paintReflect = 0.0;
  double paintSpecExp = 2.2;
  double paintLift = 0.0;

  // Preset methods
  void setSubtleOEM() {
    stretch = 120.0;
    woodTiling = 4.0;
    slopeGain = 0.3;
    reflectance = 0.10;
    revealGain = 2.0;
    specGain = 0.1;
    specPower = 80.0;
  }

  void setGlossyShowCar() {
    stretch = 240.0;
    woodTiling = 6.0;
    slopeGain = 0.55;
    reflectance = 0.18;
    revealGain = 6.0;
    specGain = 0.6;
    specPower = 180.0;
  }

  void setMattePainted() {
    printGamma = 1.6;
    paintReflect = 0.05;
    paintSpecExp = 3.0;
    paintLift = 0.04;
    revealGain = 3.0;
  }

  void setAggressiveGlow() {
    crossSharp = 800.0;
    lineHeight = 0.06;
    specPower = 220.0;
    revealGain = 7.0;
  }
}

class ShaderControlPanel extends StatefulWidget {
  final ShaderParameters parameters;
  final VoidCallback? onChanged;
  final bool isVisible;

  const ShaderControlPanel({
    super.key,
    required this.parameters,
    this.onChanged,
    this.isVisible = true,
  });

  @override
  State<ShaderControlPanel> createState() => _ShaderControlPanelState();
}

class _ShaderControlPanelState extends State<ShaderControlPanel> {
  bool _isExpanded = false;
  bool _showMinimal = true;

  void _notifyChanged() {
    widget.onChanged?.call();
  }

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
              style: const TextStyle(fontSize: 12, color: Colors.white),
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
              style: const TextStyle(fontSize: 10, color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorPicker({
    required String label,
    required Color color,
    required ValueChanged<Color> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ),
          GestureDetector(
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Pick $label'),
                  content: SingleChildScrollView(
                    child: ColorPicker(
                      color: color,
                      onColorChanged: onChanged,
                    ),
                  ),
                ),
              );
            },
            child: Container(
              width: 40,
              height: 20,
              decoration: BoxDecoration(
                color: color,
                border: Border.all(color: Colors.white),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'R:${(color.red / 255).toStringAsFixed(2)} G:${(color.green / 255).toStringAsFixed(2)} B:${(color.blue / 255).toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 10, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetButtons() {
    return Wrap(
      spacing: 8,
      children: [
        ElevatedButton(
          onPressed: () {
            widget.parameters.setSubtleOEM();
            _notifyChanged();
            setState(() {});
          },
          child: const Text('Subtle OEM', style: TextStyle(fontSize: 10)),
        ),
        ElevatedButton(
          onPressed: () {
            widget.parameters.setGlossyShowCar();
            _notifyChanged();
            setState(() {});
          },
          child: const Text('Glossy Show Car', style: TextStyle(fontSize: 10)),
        ),
        ElevatedButton(
          onPressed: () {
            widget.parameters.setMattePainted();
            _notifyChanged();
            setState(() {});
          },
          child: const Text('Matte Painted', style: TextStyle(fontSize: 10)),
        ),
        ElevatedButton(
          onPressed: () {
            widget.parameters.setAggressiveGlow();
            _notifyChanged();
            setState(() {});
          },
          child: const Text('Aggressive Glow', style: TextStyle(fontSize: 10)),
        ),
      ],
    );
  }

  Widget _buildMinimalControls() {
    return Column(
      children: [
        _buildSlider(
          label: 'Cross Thickness',
          value: widget.parameters.crossSharp,
          min: 20,
          max: 1200,
          onChanged: (value) {
            widget.parameters.crossSharp = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Line Height',
          value: widget.parameters.lineHeight,
          min: 0.02,
          max: 0.50,
          onChanged: (value) {
            widget.parameters.lineHeight = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Stretch',
          value: widget.parameters.stretch,
          min: 1,
          max: 400,
          onChanged: (value) {
            widget.parameters.stretch = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Wood Tiling',
          value: widget.parameters.woodTiling,
          min: 1,
          max: 10,
          onChanged: (value) {
            widget.parameters.woodTiling = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Slope Gain',
          value: widget.parameters.slopeGain,
          min: 0.0,
          max: 1.0,
          onChanged: (value) {
            widget.parameters.slopeGain = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Steel Reflectance',
          value: widget.parameters.reflectance,
          min: 0.02,
          max: 0.30,
          onChanged: (value) {
            widget.parameters.reflectance = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Reveal Gain',
          value: widget.parameters.revealGain,
          min: 0.0,
          max: 8.0,
          onChanged: (value) {
            widget.parameters.revealGain = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Specular Power',
          value: widget.parameters.specPower,
          min: 10,
          max: 300,
          onChanged: (value) {
            widget.parameters.specPower = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Tint Amount',
          value: widget.parameters.colorTint,
          min: 0.0,
          max: 1.0,
          onChanged: (value) {
            widget.parameters.colorTint = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Print Gamma',
          value: widget.parameters.printGamma,
          min: 0.8,
          max: 2.4,
          onChanged: (value) {
            widget.parameters.printGamma = value;
            _notifyChanged();
            setState(() {});
          },
        ),
      ],
    );
  }

  Widget _buildFullControls() {
    return Column(
      children: [
        const Text('Light Shape', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        _buildSlider(
          label: 'Cross Thickness',
          value: widget.parameters.crossSharp,
          min: 20,
          max: 1200,
          onChanged: (value) {
            widget.parameters.crossSharp = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Line Height',
          value: widget.parameters.lineHeight,
          min: 0.02,
          max: 0.50,
          onChanged: (value) {
            widget.parameters.lineHeight = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Along Falloff',
          value: widget.parameters.alongFalloff,
          min: 0.0,
          max: 3.0,
          onChanged: (value) {
            widget.parameters.alongFalloff = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Intensity Gain',
          value: widget.parameters.intensityGain,
          min: 0.01,
          max: 0.20,
          onChanged: (value) {
            widget.parameters.intensityGain = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        const SizedBox(height: 16),
        const Text('Material / Brush Grain', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        _buildSlider(
          label: 'Stretch',
          value: widget.parameters.stretch,
          min: 1,
          max: 400,
          onChanged: (value) {
            widget.parameters.stretch = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Wood Tiling',
          value: widget.parameters.woodTiling,
          min: 1,
          max: 10,
          onChanged: (value) {
            widget.parameters.woodTiling = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Brush Angle',
          value: widget.parameters.brushAngle,
          min: 0,
          max: 3.14159,
          onChanged: (value) {
            widget.parameters.brushAngle = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Grain Gamma',
          value: widget.parameters.grainGamma,
          min: 0.6,
          max: 2.0,
          onChanged: (value) {
            widget.parameters.grainGamma = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Slope Gain',
          value: widget.parameters.slopeGain,
          min: 0.0,
          max: 1.0,
          onChanged: (value) {
            widget.parameters.slopeGain = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        const SizedBox(height: 16),
        const Text('Overall Reflectance & Pop', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        _buildSlider(
          label: 'Steel Reflectance',
          value: widget.parameters.reflectance,
          min: 0.02,
          max: 0.30,
          onChanged: (value) {
            widget.parameters.reflectance = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Reveal Gain',
          value: widget.parameters.revealGain,
          min: 0.0,
          max: 8.0,
          onChanged: (value) {
            widget.parameters.revealGain = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        const SizedBox(height: 16),
        const Text('Specular', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        _buildSlider(
          label: 'Specular Gain',
          value: widget.parameters.specGain,
          min: 0.0,
          max: 3.0,
          onChanged: (value) {
            widget.parameters.specGain = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Specular Power',
          value: widget.parameters.specPower,
          min: 10,
          max: 300,
          onChanged: (value) {
            widget.parameters.specPower = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        const SizedBox(height: 16),
        const Text('Color Controls', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        _buildSlider(
          label: 'Tint Amount',
          value: widget.parameters.colorTint,
          min: 0.0,
          max: 1.0,
          onChanged: (value) {
            widget.parameters.colorTint = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildColorPicker(
          label: 'Red (accel+)',
          color: widget.parameters.colorPos,
          onChanged: (color) {
            widget.parameters.colorPos = color;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildColorPicker(
          label: 'Blue (accel-)',
          color: widget.parameters.colorNeg,
          onChanged: (color) {
            widget.parameters.colorNeg = color;
            _notifyChanged();
            setState(() {});
          },
        ),
        const SizedBox(height: 16),
        const Text('Paint / Print (London Mask)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        _buildSlider(
          label: 'Print Gamma',
          value: widget.parameters.printGamma,
          min: 0.8,
          max: 2.4,
          onChanged: (value) {
            widget.parameters.printGamma = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Paint Reflect',
          value: widget.parameters.paintReflect,
          min: 0.0,
          max: 0.40,
          onChanged: (value) {
            widget.parameters.paintReflect = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Paint Spec Exp',
          value: widget.parameters.paintSpecExp,
          min: 1.0,
          max: 4.0,
          onChanged: (value) {
            widget.parameters.paintSpecExp = value;
            _notifyChanged();
            setState(() {});
          },
        ),
        _buildSlider(
          label: 'Paint Lift',
          value: widget.parameters.paintLift,
          min: 0.0,
          max: 0.10,
          onChanged: (value) {
            widget.parameters.paintLift = value;
            _notifyChanged();
            setState(() {});
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    return Positioned(
      top: 40,
      right: 10,
      child: Container(
        width: 300,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height - 100,
        ),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.8),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white30),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  const Text(
                    'Shader Controls',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _showMinimal = !_showMinimal;
                      });
                    },
                    child: Text(
                      _showMinimal ? 'Full' : 'Minimal',
                      style: const TextStyle(color: Colors.white70, fontSize: 10),
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _isExpanded = !_isExpanded;
                      });
                    },
                    icon: Icon(
                      _isExpanded ? Icons.expand_less : Icons.expand_more,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            if (_isExpanded) ...[
              // Presets
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    const Text('Presets', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    _buildPresetButtons(),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
              // Controls
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(8.0),
                  child: _showMinimal ? _buildMinimalControls() : _buildFullControls(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Simple color picker widget
class ColorPicker extends StatelessWidget {
  final Color color;
  final ValueChanged<Color> onColorChanged;

  const ColorPicker({
    super.key,
    required this.color,
    required this.onColorChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Text('R: '),
            Expanded(
              child: Slider(
                value: color.red / 255,
                onChanged: (value) {
                  onColorChanged(Color.fromRGBO(
                    (value * 255).round(),
                    color.green,
                    color.blue,
                    1.0,
                  ));
                },
              ),
            ),
          ],
        ),
        Row(
          children: [
            const Text('G: '),
            Expanded(
              child: Slider(
                value: color.green / 255,
                onChanged: (value) {
                  onColorChanged(Color.fromRGBO(
                    color.red,
                    (value * 255).round(),
                    color.blue,
                    1.0,
                  ));
                },
              ),
            ),
          ],
        ),
        Row(
          children: [
            const Text('B: '),
            Expanded(
              child: Slider(
                value: color.blue / 255,
                onChanged: (value) {
                  onColorChanged(Color.fromRGBO(
                    color.red,
                    color.green,
                    (value * 255).round(),
                    1.0,
                  ));
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}