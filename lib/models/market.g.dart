// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Market _$MarketFromJson(Map<String, dynamic> json) => Market(
  id: json['id'] as String?,
  price: (json['price'] as num).toInt(),
  name: json['name'] as String? ?? '',
  description: json['description'] as String? ?? '',
);

Map<String, dynamic> _$MarketToJson(Market instance) => <String, dynamic>{
  'id': instance.id,
  'price': instance.price,
  'name': instance.name,
  'description': instance.description,
};
