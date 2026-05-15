import 'package:flutter/material.dart';

class PlatformChips extends StatelessWidget {
  const PlatformChips({super.key});

  static const _platforms = [
    ('小红书', '🌸'),
    ('抖音', '🎵'),
    ('微博', '📱'),
    ('公众号', '💬'),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: _platforms
          .map((p) => Chip(
                label: Text('${p.$2} ${p.$1}'),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ))
          .toList(),
    );
  }
}
