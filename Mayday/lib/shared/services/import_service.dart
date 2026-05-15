import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../models/post.dart';
import 'ai_service.dart';
import 'post_repository.dart';

part 'import_service.g.dart';

@riverpod
ImportService importService(ImportServiceRef ref) {
  return ImportService(
    ref.watch(aiServiceProvider),
    ref.watch(postRepositoryProvider),
  );
}

class ImportService {
  ImportService(this._ai, this._repo);

  final AiService _ai;
  final PostRepository _repo;
  final _uuid = const Uuid();
  final _picker = ImagePicker();

  Future<void> importFromUrl(String url) async {
    final extracted = await _ai.extractPostFromUrl(url);
    final post = extracted.copyWith(
      uuid: _uuid.v4(),
      savedAt: DateTime.now(),
    );
    await _repo.save(post);
  }

  Future<void> importFromScreenshot() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    final bytes = await image.readAsBytes();
    final extracted = await _ai.extractPostFromImage(bytes);
    final post = extracted.copyWith(
      uuid: _uuid.v4(),
      savedAt: DateTime.now(),
    );
    await _repo.save(post);
  }
}
