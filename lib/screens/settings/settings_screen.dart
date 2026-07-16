import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/app_providers.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  void _logout() async {
    await ref.read(authServiceProvider).signOut();
    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  void _changePriceConfig(BuildContext context) {
    final TextEditingController ctrl = TextEditingController(
      text: ref.read(settingsProvider)['pricePerKwh'].toString(),
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cấu hình giá điện'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Giá mỗi kWh (VND)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('HỦY')),
          TextButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text);
              if (val != null) {
                ref.read(settingsProvider.notifier).setPrice(val);
              }
              Navigator.pop(ctx);
            },
            child: const Text('LƯU'),
          ),
        ],
      ),
    );
  }

  void _changePassword(BuildContext context) {
    final TextEditingController ctrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đổi mật khẩu'),
        content: TextField(
          controller: ctrl,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Mật khẩu mới',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('HỦY')),
          TextButton(
            onPressed: () async {
              try {
                await ref.read(authServiceProvider).updatePassword(ctrl.text);
                if (mounted) {
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cập nhật mật khẩu thành công')));
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lỗi: $e')));
                }
              }
            },
            child: const Text('LƯU'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authServiceProvider).currentUser;
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(user?.displayName ?? 'Người dùng'),
            accountEmail: Text(user?.email ?? 'user@example.com'),
            currentAccountPicture: const CircleAvatar(
              child: Icon(Icons.person, size: 40),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          SwitchListTile(
            title: const Text('Chế độ tối'),
            secondary: const Icon(Icons.dark_mode),
            value: settings['darkMode'],
            onChanged: (val) {
              ref.read(settingsProvider.notifier).toggleDarkMode(val);
            },
          ),
          ListTile(
            title: const Text('Cấu hình giá điện'),
            subtitle: Text('${settings['pricePerKwh']} VND/kWh'),
            leading: const Icon(Icons.attach_money),
            onTap: () => _changePriceConfig(context),
          ),
          ListTile(
            title: const Text('Đổi mật khẩu'),
            leading: const Icon(Icons.lock),
            onTap: () => _changePassword(context),
          ),
          ListTile(
            title: const Text('Về dự án'),
            leading: const Icon(Icons.info),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Giám Sát Năng Lượng Điện 1 Pha',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2023 University Engineering Project',
              );
            },
          ),
          ListTile(
            title: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
            leading: const Icon(Icons.logout, color: Colors.red),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}
