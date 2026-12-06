import 'package:json_annotation/json_annotation.dart';

part 'report.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Report {
  const Report({
    this.id,
    this.reporter,
    this.reportedUser,
    required this.description,
    this.createdAt,
  });

  factory Report.fromJson(Map<String, dynamic> json) =>
      _$ReportFromJson(json);

  @JsonKey(includeToJson: false)
  final String? id;

  @JsonKey(includeToJson: false)
  final int? reporter;

  @JsonKey(includeToJson: false)
  final int? reportedUser;

  final String description;

  @JsonKey(includeToJson: false)
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => _$ReportToJson(this);
}