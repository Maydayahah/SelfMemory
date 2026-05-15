import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../shared/models/route_plan.dart';
import '../../../shared/services/route_repository.dart';
import '../../../shared/services/ai_service.dart';

part 'routes_provider.g.dart';

@riverpod
Future<List<RoutePlan>> routePlans(RoutePlansRef ref) async {
  final repo = ref.watch(routeRepositoryProvider);
  return repo.getPlans();
}

@riverpod
class GenerateRoute extends _$GenerateRoute {
  @override
  AsyncValue<RoutePlan?> build() => const AsyncData(null);

  Future<void> generate() async {
    state = const AsyncLoading();
    final aiService = ref.read(aiServiceProvider);
    state = await AsyncValue.guard(() => aiService.generateRoute());
    // 成功后刷新列表
    if (!state.hasError) {
      ref.invalidate(routePlansProvider);
    }
  }
}
