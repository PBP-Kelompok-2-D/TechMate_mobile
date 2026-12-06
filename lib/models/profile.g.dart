// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Profile _$ProfileFromJson(Map<String, dynamic> json) => Profile(
  id: json['id'] as String?,
  user: (json['user'] as num).toInt(),
  username: json['username'] as String? ?? '',
  avatar: json['avatar'] as String?,
  bio: json['bio'] as String? ?? '',
);

Map<String, dynamic> _$ProfileToJson(Profile instance) => <String, dynamic>{
  'user': instance.user,
  'avatar': instance.avatar,
  'bio': instance.bio,
};
