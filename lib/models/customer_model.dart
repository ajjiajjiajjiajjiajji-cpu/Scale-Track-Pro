import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:weighing_machine_manager/models/converters/timestamp_converter.dart';

part 'customer_model.freezed.dart';
part 'customer_model.g.dart';

@freezed
class CustomerModel with _$CustomerModel {
  const factory CustomerModel({
    required String id,
    required String branchId,
    required String customerName,
    @Default('') String companyName,
    required String whatsappNumberRaw,
    // Computed Fields
    @Default('') String whatsappDigits,
    @Default('') String customerNameLower,
    @Default('') String companyNameLower,
    
    // Audit logging
    String? createdBy,
    String? updatedBy,
    @TimestampConverter() DateTime? createdAt,
    @TimestampConverter() DateTime? updatedAt,
  }) = _CustomerModel;

  factory CustomerModel.fromJson(Map<String, dynamic> json) => _$CustomerModelFromJson(json);
}
