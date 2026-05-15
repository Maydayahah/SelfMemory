import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:isar/isar.dart';

part 'post.freezed.dart';
part 'post.g.dart';

@collection
@freezed
class Post with _$Post {
  const Post._();

  const factory Post({
    @Default(Isar.autoIncrement) Id id,
    required String uuid,
    required String title,
    @Default('') String description,
    required String sourceUrl,
    required String sourcePlatform,
    @Default([]) List<String> imageUrls,
    String? locationName,
    double? latitude,
    double? longitude,
    String? address,
    @Default('lifestyle') String category,
    @Default([]) List<String> tags,
    String? aiSummary,
    @Default(false) bool isVisited,
    DateTime? visitedAt,
    @Default(false) bool isFavorite,
    required DateTime savedAt,
    DateTime? updatedAt,
  }) = _Post;

  factory Post.fromJson(Map<String, dynamic> json) => _$PostFromJson(json);

  bool get hasLocation => latitude != null && longitude != null;
}
