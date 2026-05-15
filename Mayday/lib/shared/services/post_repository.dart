import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../main.dart';
import '../models/post.dart';

part 'post_repository.g.dart';

@riverpod
PostRepository postRepository(PostRepositoryRef ref) {
  return PostRepository(ref.watch(isarProvider));
}

class PostRepository {
  const PostRepository(this._isar);
  final Isar _isar;

  Future<List<Post>> getPosts({String? category}) async {
    var query = _isar.posts.where();
    if (category != null) {
      return query.filter().categoryEqualTo(category).sortBySavedAtDesc().findAll();
    }
    return query.sortBySavedAtDesc().findAll();
  }

  Future<Post?> getByUuid(String uuid) =>
      _isar.posts.filter().uuidEqualTo(uuid).findFirst();

  Future<void> save(Post post) =>
      _isar.writeTxn(() => _isar.posts.put(post));

  Future<void> delete(Id id) =>
      _isar.writeTxn(() => _isar.posts.delete(id));

  Future<void> toggleVisited(Post post) =>
      save(post.copyWith(isVisited: !post.isVisited));
}
