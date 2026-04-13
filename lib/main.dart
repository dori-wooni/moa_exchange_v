import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/app_settings_provider.dart';
import 'providers/currency_provider.dart';
import 'providers/exchange_rate_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/main_screen.dart';
import 'services/exchange_rate_service.dart';
import 'services/storage_service.dart';
import 'widgets/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await StorageService.create();
  runApp(MyApp(storage: storage));
}

class MyApp extends StatelessWidget {
  final StorageService storage;

  const MyApp({super.key, required this.storage});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<StorageService>.value(value: storage),
        ChangeNotifierProvider(
          create: (_) => AppSettingsProvider(storage)..initialize(),
        ),
        ChangeNotifierProxyProvider<AppSettingsProvider, ThemeProvider>(
          create: (ctx) => ThemeProvider(ctx.read<AppSettingsProvider>()),
          update: (_, settings, previous) =>
              previous ?? ThemeProvider(settings),
        ),
        ChangeNotifierProvider(
          create: (_) => CurrencyProvider(storage)..initialize(),
        ),
        ChangeNotifierProvider(
          create: (_) => ExchangeRateProvider(
            ExchangeRateService(),
            storage,
          )..initialize(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) => MaterialApp(
          title: '환율',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: theme.themeMode,
          home: const MainScreen(),
        ),
      ),
    );
  }
}
