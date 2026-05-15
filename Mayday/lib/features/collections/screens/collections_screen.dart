import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../core/constants/app_constants.dart';
import '../providers/collections_provider.dart';
import '../widgets/post_card.dart';
import '../widgets/category_filter_bar.dart';

class CollectionsScreen extends HookConsumerWidget {
  const CollectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = useState<String?>(null);
    final posts = ref.watch(filteredPostsProvider(selectedCategory.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的收藏'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {/* TODO: 搜索 */},
          ),
          IconButton(
            icon: const Icon(Icons.map_outlined),
            onPressed: () {/* TODO: 切换地图视图 */},
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: CategoryFilterBar(
            selected: selectedCategory.value,
            onSelected: (cat) {
              selectedCategory.value = selectedCategory.value == cat ? null : cat;
            },
          ),
        ),
      ),
      body: posts.when(
        data: (list) => list.isEmpty
            ? _EmptyState(hasFilter: selectedCategory.value != null)
            : _PostGrid(posts: list),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('加载失败: $e')),
      ),
    );
  }
}

class _PostGrid extends StatelessWidget {
  const _PostGrid({required this.posts});
  final List posts;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: posts.length,
      itemBuilder: (context, i) => PostCard(post: posts[i]),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.hasFilter});
  final bool hasFilter;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bookmark_border, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            hasFilter ? '该分类暂无收藏' : '还没有收藏，去导入吧',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey,
                ),
          ),
        ],
      ),
    );
  }
}
