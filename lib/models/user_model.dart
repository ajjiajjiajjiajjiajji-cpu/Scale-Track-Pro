import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weighing_machine_manager/models/converters/timestamp_converter.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

enum AppRole {
  @JsonValue('SUPER_ADMIN') superAdmin,
  @JsonValue('BRANCH_ADMIN') branchAdmin,
  @JsonValue('SALES') sales,
  @JsonValue('SERVICE') service,
  @JsonValue('VIEWER') viewer,
}

@freezed
class UserModel with _$UserModel {
  const factory UserModel({
    /// Firestore Document ID
    required String uid,
    required String displayName,
    required String email,
    required AppRole role,
    @Default([]) List<String> branchIds,
    @Default(true) bool active,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _UserModel;

  factory UserModel.fromJson(Map<String, dynamic> json) => _$UserModelFromJson(json);
}
