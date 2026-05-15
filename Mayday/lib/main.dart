import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'app.dart';
import 'shared/models/post.dart';
import 'shared/models/route_plan.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final isar = await _initIsar();
  runApp(
    ProviderScope(
      overrides: [isarProvider.overrideWithValue(isar)],
      child: const MaydayApp(),
    ),
  );
}

Future<Isar> _initIsar() async {
  final dir = await getApplicationDocumentsDirectory();
  return Isar.open(
    [PostSchema, RoutePlanSchema],
    directory: dir.path,
  );
}

final isarProvider = Provider<Isar>((ref) => throw UnimplementedError());
