import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weighing_machine_manager/models/converters/timestamp_converter.dart';

part 'sale_model.freezed.dart';
part 'sale_model.g.dart';

enum ItemCategory {
  @JsonValue('COMMERCIAL_SCALE') commercialScale,
  @JsonValue('CI_WEIGHT') ciWeight,
  @JsonValue('OTHER') other,
}

@freezed
class SaleModel with _$SaleModel {
  const factory SaleModel({
    required String id,
    required String branchId,
    required String customerId,
    required ItemCategory itemCategory,
    required String itemName,
    required double pricePaid,
    @TimestampConverterNotNull() required DateTime saleDate,
    @TimestampConverterNotNull() required DateTime warrantyStartDate,
    @Default(12) int warrantyMonths,
    
    // Computed field
    @TimestampConverter() DateTime? warrantyEndDate,
    
    // Audit logging
    String? createdBy,
    String? updatedBy,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _SaleModel;

  factory SaleModel.fromJson(Map<String, dynamic> json) => _$SaleModelFromJson(json);
}
