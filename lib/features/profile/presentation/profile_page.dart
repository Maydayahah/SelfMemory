import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: CircleAvatar(child: Icon(Icons.person)),
            title: Text('SelfMemory 用户'),
            subtitle: Text('已连接 iOS / Android 模型工程'),
          ),
          SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(Icons.cloud_done_outlined),
              title: Text('同步状态'),
              subtitle: Text('本地模型已就绪，云端同步待接入'),
            ),
          ),
        ],
      ),
    );
  }
}
