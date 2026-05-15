import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/models/post.dart';
import '../../../shared/services/post_repository.dart';

part 'collections_provider.g.dart';

@riverpod
Future<List<Post>> filteredPosts(
  FilteredPostsRef ref,
  String? category,
) async {
  final repo = ref.watch(postRepositoryProvider);
  return repo.getPosts(category: category);
}
