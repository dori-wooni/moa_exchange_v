import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/app_settings_provider.dart';
import '../providers/currency_provider.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _version = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (mounted) setState(() => _version = '${info.version}+${info.buildNumber}');
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    final currencies = context.watch<CurrencyProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('설정')),
      body: ListView(
        children: [
          // Decimal places
          ListTile(
            title: const Text('소수점 자리'),
            trailing: DropdownButton<int>(
              value: settings.decimalPlaces,
              items: const [
                DropdownMenuItem(value: 0, child: Text('0자리')),
                DropdownMenuItem(value: 1, child: Text('1자리')),
                DropdownMenuItem(value: 2, child: Text('2자리')),
                DropdownMenuItem(value: 4, child: Text('4자리')),
              ],
              onChanged: (v) {
                if (v != null) settings.setDecimalPlaces(v);
              },
              underline: const SizedBox(),
            ),
          ),
          const Divider(height: 1),

          // Theme
          ListTile(
            title: const Text('테마'),
            subtitle: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'system', label: Text('시스템')),
                ButtonSegment(value: 'light', label: Text('라이트')),
                ButtonSegment(value: 'dark', label: Text('다크')),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => settings.setThemeMode(s.first),
            ),
          ),
          const Divider(height: 1),

          // Reset currencies
          ListTile(
            title: const Text('기본 통화 목록으로 초기화'),
            leading: const Icon(Icons.restore),
            onTap: () => _confirmReset(context, currencies),
          ),
          const Divider(height: 1),

          // Clear cache
          ListTile(
            title: const Text('환율 캐시 삭제'),
            leading: const Icon(Icons.delete_outline),
            onTap: () => _confirmClearCache(context),
          ),
          const Divider(height: 1),

          // Attribution
          ListTile(
            title: const Text('환율 제공'),
            subtitle: const Text('ExchangeRate-API'),
            leading: const Icon(Icons.link),
            onTap: () => launchUrl(
              Uri.parse('https://www.exchangerate-api.com'),
              mode: LaunchMode.externalApplication,
            ),
          ),
          const Divider(height: 1),

          // Version
          ListTile(
            title: const Text('버전'),
            subtitle: Text(_version.isEmpty ? '불러오는 중...' : _version),
            leading: const Icon(Icons.info_outline),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, CurrencyProvider currencies) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('초기화'),
        content: const Text('통화 목록을 기본 6개로 초기화하겠습니까?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소')),
          TextButton(
            onPressed: () {
              currencies.resetToDefaults();
              Navigator.pop(ctx);
            },
            child: const Text('초기화'),
          ),
        ],
      ),
    );
  }

  void _confirmClearCache(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('캐시 삭제'),
        content: const Text('저장된 환율 데이터를 삭제하겠습니까?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('취소')),
          TextButton(
            onPressed: () async {
              final storage = context.read<StorageService>();
              await storage.clearExchangeRates();
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('캐시가 삭제되었습니다')),
                );
              }
            },
            child: const Text('삭제'),
          ),
        ],
      ),
    );
  }
}
