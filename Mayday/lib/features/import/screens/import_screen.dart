import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../providers/import_provider.dart';
import '../widgets/platform_chips.dart';

class ImportScreen extends HookConsumerWidget {
  const ImportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final urlController = useTextEditingController();
    final importState = ref.watch(importProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('导入帖子')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionHeader(title: '粘贴链接', icon: Icons.link),
            const SizedBox(height: 12),
            TextField(
              controller: urlController,
              decoration: InputDecoration(
                hintText: '粘贴小红书、抖音、微博链接...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.content_paste),
                  onPressed: () async {
                    final data = await Clipboard.getData('text/plain');
                    if (data?.text != null) {
                      urlController.text = data!.text!;
                    }
                  },
                ),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 8),
            const PlatformChips(),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: importState.isLoading
                  ? null
                  : () => ref
                      .read(importProvider.notifier)
                      .importFromUrl(urlController.text),
              icon: importState.isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download),
              label: Text(importState.isLoading ? '解析中...' : '解析并保存'),
            ),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 24),
            _SectionHeader(title: '截图导入', icon: Icons.image),
            const SizedBox(height: 12),
            _ScreenshotImportCard(
              onTap: () =>
                  ref.read(importProvider.notifier).importFromScreenshot(),
            ),
            if (importState.hasError) ...[
              const SizedBox(height: 16),
              _ErrorBanner(message: importState.error.toString()),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.icon});
  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(title, style: Theme.of(context).textTheme.titleMedium),
      ],
    );
  }
}

class _ScreenshotImportCard extends StatelessWidget {
  const _ScreenshotImportCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          border: Border.all(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.4),
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            const Text('点击选择截图'),
            const SizedBox(height: 4),
            Text(
              'AI 自动识别帖子内容',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline,
              color: Theme.of(context).colorScheme.error),
          const SizedBox(width: 8),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
