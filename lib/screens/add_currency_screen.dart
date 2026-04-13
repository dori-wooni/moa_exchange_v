import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/currency_data.dart';
import '../models/currency.dart';
import '../providers/currency_provider.dart';

class AddCurrencyScreen extends StatefulWidget {
  const AddCurrencyScreen({super.key});

  @override
  State<AddCurrencyScreen> createState() => _AddCurrencyScreenState();
}

class _AddCurrencyScreenState extends State<AddCurrencyScreen> {
  String _query = '';
  final _controller = TextEditingController();

  List<Map<String, String>> get _filtered {
    if (_query.isEmpty) return allCurrencyData;
    final q = _query.toLowerCase();
    return allCurrencyData.where((c) {
      return c['code']!.toLowerCase().contains(q) ||
          c['name']!.contains(q);
    }).toList();
  }

  List<Map<String, String>> get _popularFiltered =>
      _filtered.where((c) => popularCurrencyCodes.contains(c['code'])).toList();

  List<Map<String, String>> get _allFiltered {
    final popular = popularCurrencyCodes.toSet();
    return _filtered.where((c) => !popular.contains(c['code'])).toList();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currencyProvider = context.watch<CurrencyProvider>();

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      maxChildSize: 1.0,
      minChildSize: 0.5,
      expand: false,
      builder: (context, scrollController) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('통화 추가'),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: '통화 검색 (예: USD, 달러)',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _controller.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  children: [
                    if (_popularFiltered.isNotEmpty) ...[
                      const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text('인기 통화',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      ..._popularFiltered.map((c) => _CurrencyTile(
                            data: c,
                            isAdded: currencyProvider.containsCode(c['code']!),
                            onTap: () {
                              if (!currencyProvider.containsCode(c['code']!)) {
                                currencyProvider.addCurrency(Currency(
                                  code: c['code']!,
                                  name: c['name']!,
                                  flagEmoji: c['flag']!,
                                ));
                                Navigator.pop(context);
                              }
                            },
                          )),
                      const Divider(height: 1),
                    ],
                    if (_allFiltered.isNotEmpty) ...[
                      const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Text('전체 통화',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                      ..._allFiltered.map((c) => _CurrencyTile(
                            data: c,
                            isAdded: currencyProvider.containsCode(c['code']!),
                            onTap: () {
                              if (!currencyProvider.containsCode(c['code']!)) {
                                currencyProvider.addCurrency(Currency(
                                  code: c['code']!,
                                  name: c['name']!,
                                  flagEmoji: c['flag']!,
                                ));
                                Navigator.pop(context);
                              }
                            },
                          )),
                    ],
                    if (_filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: Text('검색 결과가 없습니다')),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CurrencyTile extends StatelessWidget {
  final Map<String, String> data;
  final bool isAdded;
  final VoidCallback onTap;

  const _CurrencyTile({
    required this.data,
    required this.isAdded,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Text(data['flag']!, style: const TextStyle(fontSize: 24)),
      title: Text(data['code']!,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      subtitle: Text(data['name']!, style: const TextStyle(fontSize: 12)),
      trailing: isAdded
          ? Icon(Icons.check, color: Theme.of(context).colorScheme.primary)
          : null,
      enabled: !isAdded,
      onTap: onTap,
    );
  }
}
