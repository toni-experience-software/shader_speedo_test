// ignore_for_file: constant_identifier_names

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/models/shader_parameters.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/models/background_theme.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/providers/shader_control_notifier.dart';
import 'package:shader_speedo_test/features/shader_controls/domain/providers/background_selection_notifier.dart';
import 'package:shader_speedo_test/features/shader_controls/view/widgets/shader_controls.dart';
import 'package:shader_speedo_test/features/config_management/view/widgets/config_management_panel.dart';

void main() => runApp(
  ProviderScope(
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: const ColorScheme.dark(
          // Professional dark theme
          surface: Color(0xFF2d2d2d), // Panel backgrounds
          surfaceContainerHigh: Color(0xFF3d3d3d), // Header sections
          onSurface: Color(0xFFf5f5f5), // Primary text
          onSurfaceVariant: Color(0xFFb0b0b0), // Secondary text
          outline: Color(0xFF404040), // Borders
          primary: ui.Color.fromARGB(255, 157, 168, 180), // Accent color
          primaryContainer: ui.Color.fromARGB(
            255,
            61,
            70,
            79,
          ), // Selection backgrounds
          errorContainer: Color(0xFF5d2f2f), // Error/delete buttons
          error: Color(0xFFd32f2f), // Error text
        ),
        scaffoldBackgroundColor: const Color(0xFF1a1a1a), // Main background
      ),
      home: const SpeedoDemo(),
    ),
  ),
);

class SpeedoDemo extends ConsumerStatefulWidget {
  const SpeedoDemo({super.key});
  @override
  ConsumerState<SpeedoDemo> createState() => _SpeedoDemoState();
}

class _SpeedoDemoState extends ConsumerState<SpeedoDemo>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  ui.Image? _wood;
  final Map<BackgroundTheme, ui.Image> _backgroundImages = {};

  // simple motion
  double _t = 0.0;
  double _angle = 0.0; // radians
  double _vel = 0.0;

  @override
  void initState() {
    super.initState();
    _load();
    _ticker = createTicker(_tick)..start();
  }

  Future<void> _load() async {
    _program = await ui.FragmentProgram.fromAsset(
      'assets/shaders/speedo_line_light_noise.frag',
    );
    _shader = _program!.fragmentShader();

    Future<ui.Image> loadImage(String path) async {
      final data = await DefaultAssetBundle.of(context).load(path);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      return frame.image;
    }

    // Load all background images
    for (final theme in BackgroundTheme.values) {
      _backgroundImages[theme] = await loadImage(theme.assetPath);
    }
    _wood = await loadImage('assets/steel.png');

    // Samplers: indices start at 0 and don't affect setFloat indices.
    // Background will be set dynamically in build method
    _shader!.setImageSampler(1, _wood!); // uWood

    if (mounted) setState(() {});
  }

  void _tick(Duration _) {
    const dt = 1 / 60.0;
    _t += dt;

    // Get animation speed from current shader parameters
    final shaderParams = ref.read(shaderControlParameterProvider);

    // New animation sequence: 10 → 12 → 2 → 10 o'clock with configurable speed
    final cycleTime = _t * (shaderParams.animationSpeed * 0.02);
    final cyclePhase = cycleTime % 1.0; // 0 to 1 repeating

    // Multi-stage animation with pause at 12 o'clock
    double target;
    if (cyclePhase <= 0.33) {
      // Stage 1: 10→12 o'clock (-60° to 0°)
      target = cyclePhase / 0.33 * 0.5; // 0 to 0.5
    } else if (cyclePhase <= 0.5) {
      // Stage 2: Pause at 12 o'clock
      target = 0.5;
    } else if (cyclePhase <= 0.83) {
      // Stage 3: 12→2 o'clock (0° to +60°)
      final progress = (cyclePhase - 0.5) / 0.33;
      target = 0.5 + progress * 0.5; // 0.5 to 1.0
    } else {
      // Stage 4: 2→10 o'clock (+60° to -60°)
      final progress = (cyclePhase - 0.83) / 0.17;
      target = 1.0 - progress; // 1.0 to 0.0
    }

    // Convert target (0-1) to angle: 10 o'clock (-60°) to 2 o'clock (+60°)
    final targetAngle = (-60.0 + target * 120.0) * math.pi / 180.0;

    // damped follow with more realistic physics
    const k = 5.0; // spring constant (reduced for smoother motion)
    const damping = 0.8; // damping factor

    _vel *= damping; // apply damping
    _vel += (targetAngle - _angle) * k * dt;
    _angle += _vel * dt;

    // calculate acceleration (derivative of velocity)

    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shaderParams = ref.watch(shaderControlParameterProvider);
    final selectedBackground = ref.watch(backgroundSelectionProvider);

    return Scaffold(
      body: Stack(
        children: [
          LayoutBuilder(
            builder: (context, c) {
              if (_shader == null ||
                  _backgroundImages.isEmpty ||
                  _wood == null) {
                return const Center(child: CircularProgressIndicator());
              }

              // Set the selected background image to shader sampler 0
              _shader!.setImageSampler(
                0,
                _backgroundImages[selectedBackground]!,
              );

              return CustomPaint(
                painter: _GlowAndNeedlePainter(
                  shader: _shader!,
                  angle: _angle,
                  accel: _vel,
                  parameters: shaderParams,
                ),
                size: Size.infinite,
              );
            },
          ),
          // Config management panel
          const ConfigManagementPanel(),
          // Shader controls panel
          const ShaderControlPanel(),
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
  final double angle; // radians
  final double accel; // signed
  final ShaderParameters parameters;

  // indices must match shader declarations
  static const i_uSize = 0; // 0,1
  static const i_uPivot = 2; // 2,3
  static const i_uDir = 4; // 4,5
  static const i_uSide = 6; // 6
  static const i_uIntensity = 7; // 7
  static const i_uTip = 8; // 8,9
  static const i_uLineHeight = 10; // 10
  static const i_uCrossSharp = 11; // 11
  static const i_uAlongFalloff = 12; // 12
  static const i_uBrushAngle = 13; // 13
  static const i_uStretch = 14; // 14
  static const i_uWoodTiling = 15; // 15
  static const i_uGrainGamma = 16; // 16
  static const i_uSlopeGain = 17; // 17
  static const i_uReflectance = 18; // 18
  static const i_uRevealGain = 19; // 19
  static const i_uSpecGain = 20; // 20
  static const i_uSpecPower = 21; // 21
  static const i_uColorPos = 22; // 22,23,24
  static const i_uColorNeg = 25; // 25,26,27
  static const i_uColorTint = 28; // 28
  static const i_uPrintGamma = 29; // 29
  static const i_uPaintReflect = 30; // 30
  static const i_uPaintSpecExp = 31; // 31
  static const i_uPaintLift = 32; // 32

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;

    final pivotPx = Offset(w * 0.5, h + h * 0.22);
    final ndir = Offset(math.sin(angle), -math.cos(angle));

    // Calculate where the needle line intersects the visible screen area
    // The needle is clipped to the lower half: y >= h * 0.5
    final clipY = h * 0.5; // top of the visible needle area

    // Find intersection of needle line with the clip boundary
    // Line equation: y = pivotPx.dy + t * ndir.dy, x = pivotPx.dx + t * ndir.dx
    // At intersection: clipY = pivotPx.dy + t * ndir.dy
    // Solve for t: t = (clipY - pivotPx.dy) / ndir.dy
    final t = (clipY - pivotPx.dy) / ndir.dy;
    final clippedTipPx = Offset(
      pivotPx.dx + t * ndir.dx,
      clipY, // exactly at the clip boundary
    );

    // Convert to UV coordinates for shader
    final pivotUV = Offset(pivotPx.dx / w, pivotPx.dy / h);
    final clippedTipUV = Offset(clippedTipPx.dx / w, clippedTipPx.dy / h);

    // Calculate the direction vector in UV space to ensure perfect alignment
    final uvDir = Offset(
      clippedTipUV.dx - pivotUV.dx,
      clippedTipUV.dy - pivotUV.dy,
    );
    final uvDirLen = math.sqrt(uvDir.dx * uvDir.dx + uvDir.dy * uvDir.dy);
    final normalizedUVDir = Offset(uvDir.dx / uvDirLen, uvDir.dy / uvDirLen);

    // Use velocity for clearer lighting:
    // Positive velocity = clockwise = red on left side = negative side
    // Negative velocity = counter-clockwise = blue on right side = positive side
    final side = accel >= 0
        ? 1.0
        : -1.0; // accel parameter is now velocity (flipped)
    final rawIntensity = (accel.abs() * parameters.intensityGain * 100);
    final intensity = rawIntensity > 0 ? rawIntensity.clamp(0.0, 1.0) : 0.25;

    // Floats
    shader.setFloat(i_uSize + 0, w);
    shader.setFloat(i_uSize + 1, h);

    shader.setFloat(i_uPivot + 0, pivotUV.dx);
    shader.setFloat(i_uPivot + 1, pivotUV.dy);

    shader.setFloat(i_uDir + 0, normalizedUVDir.dx);
    shader.setFloat(i_uDir + 1, normalizedUVDir.dy);

    shader.setFloat(i_uTip + 0, clippedTipUV.dx);
    shader.setFloat(i_uTip + 1, clippedTipUV.dy);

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
    shader.setFloat(i_uColorPos + 0, parameters.colorPos.r);
    shader.setFloat(i_uColorPos + 1, parameters.colorPos.g);
    shader.setFloat(i_uColorPos + 2, parameters.colorPos.b);

    shader.setFloat(i_uColorNeg + 0, parameters.colorNeg.r);
    shader.setFloat(i_uColorNeg + 1, parameters.colorNeg.g);
    shader.setFloat(i_uColorNeg + 2, parameters.colorNeg.b);

    shader.setFloat(i_uColorTint, parameters.colorTint);

    // Paint/print parameters
    shader.setFloat(i_uPrintGamma, parameters.printGamma);
    shader.setFloat(i_uPaintReflect, parameters.paintReflect);
    shader.setFloat(i_uPaintSpecExp, parameters.paintSpecExp);
    shader.setFloat(i_uPaintLift, parameters.paintLift);

    canvas.drawRect(Offset.zero & size, Paint()..shader = shader);

    // Use the same clipped tip position as sent to shader
    final tip = clippedTipPx;
    final needlePaint = Paint()
      ..color = Colors.red
      ..strokeWidth = 4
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
