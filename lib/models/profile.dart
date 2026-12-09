import 'package:json_annotation/json_annotation.dart';

part 'profile.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Profile {
  const Profile({
    this.id,
    required this.user,
    this.username = '',
    this.avatar,
    this.bio = '',
  });

  factory Profile.fromJson(Map<String, dynamic> json) =>
      _$ProfileFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  final int user;

  @JsonKey(includeToJson: false, defaultValue: '')
  final String username;

  final String? avatar;

  @JsonKey(defaultValue: '')
  final String bio;

  Map<String, dynamic> toJson() => _$ProfileToJson(this);
}
