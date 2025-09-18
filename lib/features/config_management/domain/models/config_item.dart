import 'package:freezed_annotation/freezed_annotation.dart';

part 'config_item.freezed.dart';
part 'config_item.g.dart';

@freezed
sealed class ConfigItem with _$ConfigItem {
  const factory ConfigItem({
    required String id,
    required String name,
    required DateTime createdAt,
    @Default(false) bool isActive,
  }) = _ConfigItem;

  factory ConfigItem.fromJson(Map<String, dynamic> json) => _$ConfigItemFromJson(json);

  const ConfigItem._();
}