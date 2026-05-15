import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/services/import_service.dart';

part 'import_provider.g.dart';

@riverpod
class Import extends _$Import {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> importFromUrl(String url) async {
    if (url.trim().isEmpty) return;
    state = const AsyncLoading();
    final service = ref.read(importServiceProvider);
    state = await AsyncValue.guard(() => service.importFromUrl(url.trim()));
  }

  Future<void> importFromScreenshot() async {
    state = const AsyncLoading();
    final service = ref.read(importServiceProvider);
    state = await AsyncValue.guard(() => service.importFromScreenshot());
  }
}
