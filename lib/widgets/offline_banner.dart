import 'package:flutter/material.dart';
import '../widgets/app_theme.dart';

class OfflineBanner extends StatelessWidget {
  final Duration cacheAge;
  final bool usingFallback;

  const OfflineBanner({
    super.key,
    required this.cacheAge,
    required this.usingFallback,
  });

  String _formatAge() {
    if (usingFallback) return '기본 환율 사용 중';
    final hours = cacheAge.inHours;
    if (hours < 1) return '방금 전 환율';
    return '$hours시간 전 환율';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppTheme.offlineBanner,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.wifi_off, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Text(
            '오프라인 · ${_formatAge()}',
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
