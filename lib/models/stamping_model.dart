import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weighing_machine_manager/models/converters/timestamp_converter.dart';
import 'package:weighing_machine_manager/models/sale_model.dart'; // To get ItemCategory

part 'stamping_model.freezed.dart';
part 'stamping_model.g.dart';

@freezed
class StampingModel with _$StampingModel {
  const factory StampingModel({
    required String id,
    required String branchId,
    required String customerId,
    String? saleId,
    required ItemCategory itemCategory,
    required String stampingNumber,
    @TimestampConverterNotNull() required DateTime stampingDate,
    @Default(12) int validityMonths,
    
    // Computed fields
    int? stampingYear,
    @TimestampConverter() DateTime? validUntil,
    @Default(false) bool duplicateInYear,
    @Default('') String stampingNumberNorm,
    
    // Audit logging
    String? createdBy,
    String? updatedBy,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _StampingModel;

  factory StampingModel.fromJson(Map<String, dynamic> json) => _$StampingModelFromJson(json);
}
