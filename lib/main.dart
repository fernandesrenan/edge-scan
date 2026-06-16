import 'package:flutter/material.dart';

import 'models/model_variant.dart';
import 'screens/home_screen.dart';
import 'screens/model_setup_screen.dart';
import 'services/gemma_service.dart';
import 'services/settings_service.dart';
import 'widgets/loading_view.dart';

void main() {
  runApp(const EdgeScanApp());
}

class EdgeScanApp extends StatelessWidget {
  const EdgeScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EdgeScan',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: const AppRoot(),
    );
  }
}

/// Initializes flutter_gemma and routes to the model download screen on
/// first run, or straight to [HomeScreen] once the active variant is ready.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  late Future<({ModelVariant variant, bool installed})> _future;

  @override
  void initState() {
    super.initState();
    _future = _prepare();
  }

  Future<({ModelVariant variant, bool installed})> _prepare() async {
    await GemmaService.initialize();
    final variant = await SettingsService.getActiveVariant();
    final installed = await GemmaService.isInstalled(variant);
    return (variant: variant, installed: installed);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(child: Text('Erro ao iniciar: ${snapshot.error}')),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(body: LoadingView(message: 'Iniciando...'));
        }
        final state = snapshot.data!;
        if (!state.installed) {
          return ModelSetupScreen(
            variant: state.variant,
            onDone: () => setState(() {
              _future = _prepare();
            }),
          );
        }
        return const HomeScreen();
      },
    );
  }
}
