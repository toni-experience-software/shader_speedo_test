import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'shader_controls.dart';

void main() => runApp(const MaterialApp(debugShowCheckedModeBanner: false, home: SpeedoDemo()));

class SpeedoDemo extends StatefulWidget {
  const SpeedoDemo({super.key});
  @override
  State<SpeedoDemo> createState() => _SpeedoDemoState();
}

class _SpeedoDemoState extends State<SpeedoDemo> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  ui.Image? _london, _wood;

  // simple motion
  double _t = 0.0;
  double _angle = 0.0;      // radians
  double _vel = 0.0;
  double _prevAngle = 0.0;
  double _prevVel = 0.0;
  double _accel = 0.0;

  // Shader controls
  final ShaderParameters _shaderParams = ShaderParameters();
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _load();
    _ticker = createTicker(_tick)..start();
  }

  Future<void> _load() async {
    _program = await ui.FragmentProgram.fromAsset('assets/shaders/speedo_line_light.frag');
    _shader = _program!.fragmentShader();

    Future<ui.Image> loadImage(String path) async {
      final data = await DefaultAssetBundle.of(context).load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      return frame.image;
    }

    _london = await loadImage('assets/background.png');
    _wood   = await loadImage('assets/steel.png');

    // Samplers: indices start at 0 and don't affect setFloat indices.
    _shader!.setImageSampler(0, _london!); // uLondon
    _shader!.setImageSampler(1, _wood!);   // uWood

    if (mounted) setState(() {});
  }

  void _tick(Duration _) {
    const dt = 1 / 60.0;
    _t += dt;

    // target motion
    final target = 0.5 + 0.5 * math.sin(_t * 0.1);
    final minDeg = -60.0, maxDeg = 60.0;
    final targetAngle = (minDeg + target * (maxDeg - minDeg)) * math.pi / 180.0;

    // damped follow
    const k = 8.0;
    _vel += (targetAngle - _angle) * k * dt;
    _angle += _vel * dt;

    // derivatives
    _accel = (_vel - _prevVel) / dt;
    _prevVel = _vel;
    _prevAngle = _angle;

    if (mounted) setState(() {});
  }

  @override
  void dispose() { _ticker.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          LayoutBuilder(builder: (context, c) {
            if (_shader == null || _london == null || _wood == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return CustomPaint(
              painter: _GlowAndNeedlePainter(
                shader: _shader!,
                angle: _angle,
                accel: _accel * 100,
                parameters: _shaderParams,
              ),
              size: Size.infinite,
            );
          }),
          // Toggle button for controls
          Positioned(
            top: 40,
            left: 10,
            child: IconButton(
              onPressed: () {
                setState(() {
                  _showControls = !_showControls;
                });
              },
              icon: Icon(
                _showControls ? Icons.visibility_off : Icons.visibility,
                color: Colors.white,
              ),
            ),
          ),
          // Shader controls panel
          ShaderControlPanel(
            parameters: _shaderParams,
            isVisible: _showControls,
            onChanged: () {
              setState(() {}); // Trigger repaint
            },
          ),
        ],
      ),
    );
  }
}
class _GlowAndNeedlePainter extends CustomPainter {
  _GlowAndNeedlePainter({
    required this.shader,
    required this.angle,
    required this.accel,
    required this.parameters,
  });
  final ui.FragmentShader shader;
  final double angle;  // radians
  final double accel;  // signed
  final ShaderParameters parameters;

  // indices must match shader declarations
  static const i_uSize = 0;
  static const i_uPivot = 2;
  static const i_uDir = 4;
  static const i_uSide = 6;
  static const i_uIntensity = 7;
  static const i_uLineHeight = 8;
  static const i_uCrossSharp = 9;
  static const i_uAlongFalloff = 10;
  static const i_uBrushAngle = 11;
  static const i_uStretch = 12;
  static const i_uWoodTiling = 13;
  static const i_uGrainGamma = 14;
  static const i_uSlopeGain = 15;
  static const i_uReflectance = 16;
  static const i_uRevealGain = 17;
  static const i_uSpecGain = 18;
  static const i_uSpecPower = 19;
  static const i_uColorPos = 20; // 20..22
  static const i_uColorNeg = 23; // 23..25
  static const i_uColorTint = 26;
  static const i_uPrintGamma = 27;
  static const i_uPaintReflect = 28;
  static const i_uPaintSpecExp = 29;
  static const i_uPaintLift = 30;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    final pivotPx = Offset(w * 0.5, h + h * 0.22);
    
    // Your needle direction as before:
    final dirPix = Offset(math.sin(angle), -math.cos(angle)); // direction only
    
    // Build the *same* line you draw: pivot -> tip (unclipped)
    final tipPx = pivotPx + dirPix * (h * 1.2);
    
    // Convert to shader inputs in the *same* space:
    final pivotUV = Offset(pivotPx.dx / w, pivotPx.dy / h);
    final tipUV   = Offset(tipPx.dx / w,   tipPx.dy / h);
    
    // uDir = normalize(tipUV - pivotUV)  (exact line direction)
    final d = Offset(tipUV.dx - pivotUV.dx, tipUV.dy - pivotUV.dy);
    final len = math.sqrt(d.dx * d.dx + d.dy * d.dy);
    final udir = Offset(d.dx / len, d.dy / len);
    
    // Keep the normalized direction for needle drawing
    final ndir = Offset(dirPix.dx, dirPix.dy);

    final side = accel >= 0 ? 1.0 : -1.0;
    final rawIntensity = (accel.abs() * parameters.intensityGain);
    final intensity = rawIntensity > 0 ? rawIntensity.clamp(0.0, 1.0) : 0.25;

    // Floats
    shader.setFloat(i_uSize + 0, w);
    shader.setFloat(i_uSize + 1, h);

    shader.setFloat(i_uPivot + 0, pivotUV.dx);
    shader.setFloat(i_uPivot + 1, pivotUV.dy);

    shader.setFloat(i_uDir + 0, udir.dx);
    shader.setFloat(i_uDir + 1, udir.dy);

    shader.setFloat(i_uSide, side);
    shader.setFloat(i_uIntensity, intensity);

    // Light shape parameters
    shader.setFloat(i_uLineHeight, parameters.lineHeight);
    shader.setFloat(i_uCrossSharp, parameters.crossSharp);
    shader.setFloat(i_uAlongFalloff, parameters.alongFalloff);

    // Material/brush grain parameters
    shader.setFloat(i_uBrushAngle, parameters.brushAngle);
    shader.setFloat(i_uStretch, parameters.stretch);
    shader.setFloat(i_uWoodTiling, parameters.woodTiling);
    shader.setFloat(i_uGrainGamma, parameters.grainGamma);
    shader.setFloat(i_uSlopeGain, parameters.slopeGain);

    // Overall reflectance parameters
    shader.setFloat(i_uReflectance, parameters.reflectance);
    shader.setFloat(i_uRevealGain, parameters.revealGain);
    shader.setFloat(i_uSpecGain, parameters.specGain);
    shader.setFloat(i_uSpecPower, parameters.specPower);

    // Color parameters
    shader.setFloat(i_uColorPos + 0, parameters.colorPos.red / 255.0);
    shader.setFloat(i_uColorPos + 1, parameters.colorPos.green / 255.0);
    shader.setFloat(i_uColorPos + 2, parameters.colorPos.blue / 255.0);

    shader.setFloat(i_uColorNeg + 0, parameters.colorNeg.red / 255.0);
    shader.setFloat(i_uColorNeg + 1, parameters.colorNeg.green / 255.0);
    shader.setFloat(i_uColorNeg + 2, parameters.colorNeg.blue / 255.0);

    shader.setFloat(i_uColorTint, parameters.colorTint);

    // Paint/print parameters
    shader.setFloat(i_uPrintGamma, parameters.printGamma);
    shader.setFloat(i_uPaintReflect, parameters.paintReflect);
    shader.setFloat(i_uPaintSpecExp, parameters.paintSpecExp);
    shader.setFloat(i_uPaintLift, parameters.paintLift);

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);

    // clip the needle to the LOWER half
    final tip = pivotPx + ndir * (h * 1.2);
    final needlePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, h * 0.5, w, h * 0.5));
    canvas.drawLine(pivotPx, tip, needlePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlowAndNeedlePainter old) =>
      old.angle != angle || old.accel != accel || old.parameters != parameters;
}
