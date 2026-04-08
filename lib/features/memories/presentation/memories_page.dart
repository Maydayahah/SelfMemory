import 'package:flutter/material.dart';

import '../domain/memory_entry.dart';

class MemoriesPage extends StatelessWidget {
  const MemoriesPage({super.key});

  static final List<MemoryEntry> _mockEntries = [
    MemoryEntry(
      id: 'm-001',
      title: '周会灵感',
      note: '为 SelfMemory 增加“按场景回顾”能力。',
      createdAt: DateTime(2026, 4, 8, 10, 30),
    ),
    MemoryEntry(
      id: 'm-002',
      title: '旅行片段',
      note: '拍下外滩夜景，记录当时的心情。',
      createdAt: DateTime(2026, 4, 7, 20, 45),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SelfMemory')),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _mockEntries.length,
        separatorBuilder: (context, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final entry = _mockEntries[index];
          return Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              title: Text(entry.title),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(entry.note),
              ),
              trailing: Text(
                '${entry.createdAt.month}/${entry.createdAt.day}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          );
        },
      ),
    );
  }
}
