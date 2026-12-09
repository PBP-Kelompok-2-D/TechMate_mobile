import 'package:json_annotation/json_annotation.dart';

part 'market.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Market {
  const Market({
    this.id,
    required this.price,
    this.name = '',
    this.description = '',
  });

  factory Market.fromJson(Map<String, dynamic> json) =>
      _$MarketFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final int price;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String? name;

  @JsonKey(defaultValue: '')
  final String description;

  Map<String, dynamic> toJson() => _$MarketToJson(this);
}