// ignore_for_file: invalid_annotation_target

import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'shader_parameters.freezed.dart';
part 'shader_parameters.g.dart';

@freezed
sealed class ShaderParameters with _$ShaderParameters {
  const factory ShaderParameters({
    @Default(980.0) double crossSharp,
    @Default(0.10) double lineHeight,
    @Default(.001) double alongFalloff,
    @Default(0.6) double intensityGain,
    @Default(1.0) double stretch,
    @Default(1.0) double woodTiling,
    @Default(0.0) double brushAngle,
    @Default(1.0) double grainGamma,
    @Default(0.45) double slopeGain,
    @Default(0.14) double reflectance,
    @Default(5.2) double revealGain,
    @Default(0.2) double specGain,
    @Default(100.0) double specPower,
    @Default(1.0) double colorTint,
    @JsonKey(fromJson: _colorFromJson, toJson: _colorToJson)
    @Default(Color.fromRGBO(255, 51, 13, 1.0)) Color colorPos,
    @JsonKey(fromJson: _colorFromJson, toJson: _colorToJson)
    @Default(Color.fromRGBO(64, 140, 255, 1.0)) Color colorNeg,
    @Default(1.4) double printGamma,
    @Default(0.0) double paintReflect,
    @Default(2.2) double paintSpecExp,
    @Default(0.0) double paintLift,
    @Default(1.0) double animationSpeed,
  }) = _ShaderParameters;

  factory ShaderParameters.fromJson(Map<String, dynamic> json) => _$ShaderParametersFromJson(json);

  const ShaderParameters._();

}

Color _colorFromJson(int value) => Color(value);
int _colorToJson(Color color) => color.toARGB32();