import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../providers/routes_provider.dart';
import '../widgets/route_plan_card.dart';

class RoutesScreen extends ConsumerWidget {
  const RoutesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(routePlansProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('打卡路线'),
        actions: [
          FilledButton.tonal(
            onPressed: () => _showGenerateDialog(context, ref),
            child: const Text('AI 规划'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: plans.when(
        data: (list) => list.isEmpty
            ? const _EmptyRoutesState()
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) => RoutePlanCard(plan: list[i]),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败: $e')),
      ),
    );
  }

  void _showGenerateDialog(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _GenerateRouteSheet(),
    );
  }
}

class _GenerateRouteSheet extends HookConsumerWidget {
  const _GenerateRouteSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final generateState = ref.watch(generateRouteProvider);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('AI 路线规划',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            '根据你的收藏内容，AI 将为你推荐最佳打卡顺序',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
          const SizedBox(height: 24),
          // TODO: 日期选择、时长、偏好设置
          FilledButton.icon(
            onPressed: generateState.isLoading
                ? null
                : () => ref
                    .read(generateRouteProvider.notifier)
                    .generate(),
            icon: generateState.isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.auto_awesome),
            label: Text(generateState.isLoading ? '规划中...' : '开始规划'),
          ),
        ],
      ),
    );
  }
}

class _EmptyRoutesState extends StatelessWidget {
  const _EmptyRoutesState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.route, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            '还没有路线计划',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            '先收藏一些帖子，再让 AI 帮你规划',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
