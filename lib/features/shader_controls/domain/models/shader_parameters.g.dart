// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shader_parameters.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ShaderParameters _$ShaderParametersFromJson(Map<String, dynamic> json) =>
    _ShaderParameters(
      crossSharp: (json['crossSharp'] as num?)?.toDouble() ?? 980.0,
      lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 0.10,
      alongFalloff: (json['alongFalloff'] as num?)?.toDouble() ?? .001,
      intensityGain: (json['intensityGain'] as num?)?.toDouble() ?? 0.6,
      stretch: (json['stretch'] as num?)?.toDouble() ?? 1.0,
      woodTiling: (json['woodTiling'] as num?)?.toDouble() ?? 1.0,
      brushAngle: (json['brushAngle'] as num?)?.toDouble() ?? 0.0,
      grainGamma: (json['grainGamma'] as num?)?.toDouble() ?? 1.0,
      slopeGain: (json['slopeGain'] as num?)?.toDouble() ?? 0.45,
      reflectance: (json['reflectance'] as num?)?.toDouble() ?? 0.14,
      revealGain: (json['revealGain'] as num?)?.toDouble() ?? 5.2,
      specGain: (json['specGain'] as num?)?.toDouble() ?? 0.2,
      specPower: (json['specPower'] as num?)?.toDouble() ?? 100.0,
      colorTint: (json['colorTint'] as num?)?.toDouble() ?? 1.0,
      colorPos: json['colorPos'] == null
          ? const Color.fromRGBO(255, 51, 13, 1.0)
          : _colorFromJson((json['colorPos'] as num).toInt()),
      colorNeg: json['colorNeg'] == null
          ? const Color.fromRGBO(64, 140, 255, 1.0)
          : _colorFromJson((json['colorNeg'] as num).toInt()),
      printGamma: (json['printGamma'] as num?)?.toDouble() ?? 1.4,
      paintReflect: (json['paintReflect'] as num?)?.toDouble() ?? 0.0,
      paintSpecExp: (json['paintSpecExp'] as num?)?.toDouble() ?? 2.2,
      paintLift: (json['paintLift'] as num?)?.toDouble() ?? 0.0,
      animationSpeed: (json['animationSpeed'] as num?)?.toDouble() ?? 1.0,
    );

Map<String, dynamic> _$ShaderParametersToJson(_ShaderParameters instance) =>
    <String, dynamic>{
      'crossSharp': instance.crossSharp,
      'lineHeight': instance.lineHeight,
      'alongFalloff': instance.alongFalloff,
      'intensityGain': instance.intensityGain,
      'stretch': instance.stretch,
      'woodTiling': instance.woodTiling,
      'brushAngle': instance.brushAngle,
      'grainGamma': instance.grainGamma,
      'slopeGain': instance.slopeGain,
      'reflectance': instance.reflectance,
      'revealGain': instance.revealGain,
      'specGain': instance.specGain,
      'specPower': instance.specPower,
      'colorTint': instance.colorTint,
      'colorPos': _colorToJson(instance.colorPos),
      'colorNeg': _colorToJson(instance.colorNeg),
      'printGamma': instance.printGamma,
      'paintReflect': instance.paintReflect,
      'paintSpecExp': instance.paintSpecExp,
      'paintLift': instance.paintLift,
      'animationSpeed': instance.animationSpeed,
    };
