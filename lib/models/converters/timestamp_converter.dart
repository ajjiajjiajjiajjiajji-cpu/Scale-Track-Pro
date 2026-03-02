import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

class TimestampConverter implements JsonConverter<DateTime?, Object?> {
  const TimestampConverter();

  @override
  DateTime? fromJson(Object? json) {
    if (json is Timestamp) return json.toDate();
    if (json is num) return DateTime.fromMillisecondsSinceEpoch(json.toInt());
    if (json is String) return DateTime.tryParse(json);
    return null;
  }

  @override
  Object? toJson(DateTime? date) => date == null ? null : Timestamp.fromDate(date);
}

class TimestampConverterNotNull implements JsonConverter<DateTime, Object> {
  const TimestampConverterNotNull();

  @override
  DateTime fromJson(Object json) {
    if (json is Timestamp) return json.toDate();
    if (json is num) return DateTime.fromMillisecondsSinceEpoch(json.toInt());
    if (json is String) return DateTime.parse(json);
    return DateTime.now(); // Fallback
  }

  @override
  Object toJson(DateTime date) => Timestamp.fromDate(date);
}
