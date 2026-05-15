import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/services/post_repository.dart';
import '../../../shared/services/route_repository.dart';

part 'profile_provider.freezed.dart';
part 'profile_provider.g.dart';

@freezed
class UserStats with _$UserStats {
  const factory UserStats({
    required int totalPosts,
    required int visitedPosts,
    required int totalRoutes,
  }) = _UserStats;
}

@riverpod
Future<UserStats> userStats(UserStatsRef ref) async {
  final postRepo = ref.watch(postRepositoryProvider);
  final routeRepo = ref.watch(routeRepositoryProvider);

  final posts = await postRepo.getPosts();
  final routes = await routeRepo.getPlans();

  return UserStats(
    totalPosts: posts.length,
    visitedPosts: posts.where((p) => p.isVisited).length,
    totalRoutes: routes.length,
  );
}
