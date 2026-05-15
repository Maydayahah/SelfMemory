import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:isar/isar.dart';

part 'route_plan.freezed.dart';
part 'route_plan.g.dart';

@collection
@freezed
class RoutePlan with _$RoutePlan {
  const RoutePlan._();

  const factory RoutePlan({
    @Default(Isar.autoIncrement) Id id,
    required String uuid,
    required String title,
    @Default('') String description,
    required String aiSuggestion,
    @Default([]) List<RoutePlanStop> stops,
    required DateTime plannedDate,
    @Default(false) bool isCompleted,
    DateTime? completedAt,
    required DateTime createdAt,
  }) = _RoutePlan;

  factory RoutePlan.fromJson(Map<String, dynamic> json) =>
      _$RoutePlanFromJson(json);
}

@freezed
class RoutePlanStop with _$RoutePlanStop {
  const factory RoutePlanStop({
    required String postUuid,
    required String locationName,
    required double latitude,
    required double longitude,
    required int order,
    @Default('') String note,
    String? estimatedDuration,
  }) = _RoutePlanStop;

  factory RoutePlanStop.fromJson(Map<String, dynamic> json) =>
      _$RoutePlanStopFromJson(json);
}
