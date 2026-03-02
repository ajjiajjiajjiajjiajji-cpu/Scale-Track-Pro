import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weighing_machine_manager/models/converters/timestamp_converter.dart';

part 'branch_model.freezed.dart';
part 'branch_model.g.dart';

@freezed
class BranchModel with _$BranchModel {
  const factory BranchModel({
    /// Firestore Document ID
    required String id,
    required String name,
    String? address,
    @Default(true) bool active,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _BranchModel;

  factory BranchModel.fromJson(Map<String, dynamic> json) => _$BranchModelFromJson(json);
}
