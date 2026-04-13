import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CustomKeypad extends StatelessWidget {
  final void Function(String key) onKey;

  const CustomKeypad({super.key, required this.onKey});

  static const _keys = [
    ['7', '8', '9'],
    ['4', '5', '6'],
    ['1', '2', '3'],
    ['AC', '0', '.', '←'],
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFFFFF);
    final keyColor = isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF0F0F0);
    final textColor = isDark ? Colors.white : Colors.black87;
    final accentColor = Theme.of(context).colorScheme.primary;

    return Container(
      color: bgColor,
      height: 240,
      child: Column(
        children: _keys.map((row) {
          return Expanded(
            child: Row(
              children: row.map((key) {
                final isAC = key == 'AC';
                final isBack = key == '←';
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      onKey(key);
                    },
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isAC
                            ? accentColor.withValues(alpha: 0.15)
                            : keyColor,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                        child: Text(
                          key,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                            color: isAC || isBack ? accentColor : textColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }
}
