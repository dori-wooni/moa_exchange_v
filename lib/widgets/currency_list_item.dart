import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models/currency.dart';
import 'app_theme.dart';

class CurrencyListItem extends StatelessWidget {
  final Currency currency;
  final bool isBase;
  final double? convertedAmount;
  final int decimalPlaces;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onToggleFavorite;
  final bool canDelete;

  const CurrencyListItem({
    super.key,
    required this.currency,
    required this.isBase,
    required this.convertedAmount,
    required this.decimalPlaces,
    required this.onTap,
    required this.onDelete,
    required this.onToggleFavorite,
    required this.canDelete,
  });

  String _formatAmount(double amount) {
    final formatter = NumberFormat(
      '#,##0${decimalPlaces > 0 ? '.${List.filled(decimalPlaces, '0').join()}' : ''}',
    );
    return formatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseBg = isDark ? AppTheme.baseCurrencyBgDark : AppTheme.baseCurrencyBgLight;
    final bg = isBase ? baseBg : Colors.transparent;

    return Slidable(
      key: ValueKey(currency.code),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: canDelete ? (_) => onDelete() : null,
            backgroundColor: canDelete ? Colors.red : Colors.grey,
            foregroundColor: Colors.white,
            icon: Icons.delete,
            label: '삭제',
          ),
        ],
      ),
      child: GestureDetector(
        onTap: onTap,
        onLongPress: () {
          if (convertedAmount != null) {
            Clipboard.setData(
                ClipboardData(text: _formatAmount(convertedAmount!)));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    '${currency.code} ${_formatAmount(convertedAmount!)} 복사됨'),
                duration: const Duration(seconds: 2),
              ),
            );
          }
        },
        child: Container(
          height: 64,
          decoration: BoxDecoration(
            color: bg,
            border: isBase
                ? const Border(
                    left: BorderSide(color: AppTheme.baseCurrencyBorder, width: 3))
                : null,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              // Flag + info
              Text(currency.flagEmoji, style: const TextStyle(fontSize: 24)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          currency.code,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        if (isBase) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(
                              color: AppTheme.baseCurrencyBorder
                                  .withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text(
                              '기준 통화',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: AppTheme.baseCurrencyBorder),
                            ),
                          ),
                        ],
                      ],
                    ),
                    Text(
                      currency.name,
                      style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.mutedColor(context)),
                    ),
                  ],
                ),
              ),
              // Amount
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    convertedAmount != null
                        ? _formatAmount(convertedAmount!)
                        : '—',
                    style: GoogleFonts.robotoMono(
                      fontSize: isBase ? 24 : 20,
                      fontWeight:
                          isBase ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              ),
              // Favorite + drag handle (고정 너비로 금액과 분리)
              SizedBox(
                width: 56,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: onToggleFavorite,
                      child: Icon(
                        currency.isFavorite ? Icons.star : Icons.star_border,
                        size: 20,
                        color: currency.isFavorite
                            ? Colors.amber
                            : AppTheme.mutedColor(context),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.drag_handle,
                        color: AppTheme.mutedColor(context), size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
