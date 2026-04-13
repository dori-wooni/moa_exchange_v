import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/app_settings_provider.dart';
import '../providers/currency_provider.dart';
import '../providers/exchange_rate_provider.dart';
import '../utils/input_validator.dart';
import '../widgets/currency_list_item.dart';
import '../widgets/custom_keypad.dart';
import '../widgets/offline_banner.dart';
import 'add_currency_screen.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  /// 기준통화 변경 직후 첫 숫자 입력 시 기존 값을 초기화하기 위한 플래그
  bool _justChangedBase = false;

  void _onKey(String key, AppSettingsProvider settingsProvider) {
    final current = settingsProvider.lastInputValue;
    String? next;

    if (key == 'AC') {
      next = '0';
      _justChangedBase = false;
    } else if (key == '←') {
      next = InputValidator.backspace(current);
    } else if (key == '.') {
      next = InputValidator.appendDecimal(current);
    } else {
      // 숫자 키 (0~9)
      if (_justChangedBase) {
        // 기준통화 변경 후 첫 숫자: 초기화 후 해당 숫자로 시작
        next = key == '0' ? '0' : key;
        setState(() => _justChangedBase = false);
      } else {
        next = InputValidator.appendDigit(current, key);
        if (next == null) {
          HapticFeedback.heavyImpact();
        }
      }
    }

    if (next != null) {
      settingsProvider.setInput(next);
    }
  }

  void _onTapCurrency(
    String code,
    AppSettingsProvider settingsProvider,
    ExchangeRateProvider rateProvider,
  ) {
    if (code == settingsProvider.baseCurrencyCode) return;

    final inputAmount = InputValidator.parseInput(
      settingsProvider.lastInputValue,
    );
    final rates = rateProvider.rates;
    final converted = rates.convert(
      inputAmount,
      settingsProvider.baseCurrencyCode,
      code,
    );

    final newInput = converted != null
        ? converted.toStringAsFixed(
            converted == converted.roundToDouble()
                ? 0
                : InputValidator.maxDecimalDigits,
          )
        : '0';

    // Trim trailing zeros after decimal
    String cleaned = newInput;
    if (cleaned.contains('.')) {
      cleaned = cleaned.replaceAll(RegExp(r'0+$'), '');
      if (cleaned.endsWith('.')) {
        cleaned = cleaned.substring(0, cleaned.length - 1);
      }
    }

    final parsed = double.tryParse(cleaned) ?? 0;
    if (parsed > 999999999) {
      settingsProvider.setBaseCurrency(code);
      settingsProvider.setInput('0');
    } else {
      settingsProvider.setBaseCurrency(code);
      settingsProvider.setInput(cleaned.isEmpty ? '0' : cleaned);
    }

    setState(() => _justChangedBase = true);
  }

  void _confirmDelete(
    BuildContext context,
    String code,
    String baseCurrencyCode,
    CurrencyProvider provider,
  ) {
    if (code == baseCurrencyCode) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('기준 통화는 삭제할 수 없습니다')));
      return;
    }
    if (provider.currencies.length <= 2) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('최소 2개의 통화가 필요합니다')));
      return;
    }
    provider.removeCurrency(code, baseCurrencyCode);
  }

  @override
  Widget build(BuildContext context) {
    final rateProvider = context.watch<ExchangeRateProvider>();
    final currencyProvider = context.watch<CurrencyProvider>();
    final settingsProvider = context.watch<AppSettingsProvider>();

    final inputAmount = InputValidator.parseInput(
      settingsProvider.lastInputValue,
    );
    final baseCurrencyCode = settingsProvider.baseCurrencyCode;
    final decimalPlaces = settingsProvider.decimalPlaces;
    final rates = rateProvider.rates;

    String lastUpdated() {
      final dt = rates.lastUpdated.toLocal();
      return '환율 기준: ${DateFormat('yyyy.MM.dd HH:mm').format(dt)}';
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('모아환율'),
        actions: [
          rateProvider.isLoading
              ? const Padding(
                  padding: EdgeInsets.all(14),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () => rateProvider.refresh(),
                ),
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (rateProvider.isOffline)
            OfflineBanner(
              cacheAge: rateProvider.cacheAge,
              usingFallback: rateProvider.usingFallback,
            ),
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 4, bottom: 2),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                lastUpdated(),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(
                    context,
                  ).textTheme.bodySmall?.color?.withValues(alpha: 0.6),
                ),
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => rateProvider.refresh(),
              child: ReorderableListView.builder(
                itemCount: currencyProvider.currencies.length + 1,
                onReorder: (oldIndex, newIndex) {
                  if (oldIndex >= currencyProvider.currencies.length ||
                      newIndex > currencyProvider.currencies.length) {
                    return;
                  }
                  currencyProvider.reorder(oldIndex, newIndex);
                },
                buildDefaultDragHandles: false,
                itemBuilder: (context, index) {
                  if (index == currencyProvider.currencies.length) {
                    return _AddCurrencyButton(key: const ValueKey('add_btn'));
                  }
                  final currency = currencyProvider.currencies[index];
                  final isBase = currency.code == baseCurrencyCode;
                  final converted = isBase
                      ? inputAmount
                      : rates.convert(
                          inputAmount,
                          baseCurrencyCode,
                          currency.code,
                        );

                  return ReorderableDragStartListener(
                    key: ValueKey(currency.code),
                    index: index,
                    child: CurrencyListItem(
                      currency: currency,
                      isBase: isBase,
                      convertedAmount: converted,
                      decimalPlaces: decimalPlaces,
                      onTap: () => _onTapCurrency(
                        currency.code,
                        settingsProvider,
                        rateProvider,
                      ),
                      onDelete: () => _confirmDelete(
                        context,
                        currency.code,
                        baseCurrencyCode,
                        currencyProvider,
                      ),
                      onToggleFavorite: () =>
                          currencyProvider.toggleFavorite(currency.code),
                      canDelete:
                          !isBase && currencyProvider.currencies.length > 2,
                    ),
                  );
                },
              ),
            ),
          ),
          CustomKeypad(onKey: (key) => _onKey(key, settingsProvider)),
        ],
      ),
    );
  }
}

class _AddCurrencyButton extends StatelessWidget {
  const _AddCurrencyButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          builder: (_) => const AddCurrencyScreen(),
        ),
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.5),
              style: BorderStyle.solid,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                '통화 추가',
                style: TextStyle(color: Theme.of(context).colorScheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
