import 'package:isar/isar.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../main.dart';
import '../models/route_plan.dart';

part 'route_repository.g.dart';

@riverpod
RouteRepository routeRepository(RouteRepositoryRef ref) {
  return RouteRepository(ref.watch(isarProvider));
}

class RouteRepository {
  const RouteRepository(this._isar);
  final Isar _isar;

  Future<List<RoutePlan>> getPlans() =>
      _isar.routePlans.where().sortByCreatedAtDesc().findAll();

  Future<void> save(RoutePlan plan) =>
      _isar.writeTxn(() => _isar.routePlans.put(plan));

  Future<void> delete(Id id) =>
      _isar.writeTxn(() => _isar.routePlans.delete(id));
}
