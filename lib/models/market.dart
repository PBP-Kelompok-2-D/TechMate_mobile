import 'package:json_annotation/json_annotation.dart';

part 'market.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Market {
  const Market({
    this.id,
    this.name = '',
    required this.price,
    this.description = '',
  });

  factory Market.fromJson(Map<String, dynamic> json) =>
      _$MarketFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;
  final String? name;

  final int price;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String? description;

  Map<String, dynamic> toJson() => _$MarketToJson(this);
}