// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'config_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_ConfigItem _$ConfigItemFromJson(Map<String, dynamic> json) => _ConfigItem(
  id: json['id'] as String,
  name: json['name'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  isActive: json['isActive'] as bool? ?? false,
);

Map<String, dynamic> _$ConfigItemToJson(_ConfigItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'createdAt': instance.createdAt.toIso8601String(),
      'isActive': instance.isActive,
    };
