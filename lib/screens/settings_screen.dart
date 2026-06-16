import 'package:flutter/material.dart';

import '../models/model_variant.dart';
import '../services/gemma_service.dart';
import '../services/settings_service.dart';
import 'model_setup_screen.dart';

/// Lets the user switch between Gemma 4 E2B and E4B for the regular
/// (non-benchmark) screens.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ModelVariant? _active;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final variant = await SettingsService.getActiveVariant();
    if (mounted) setState(() => _active = variant);
  }

  Future<void> _select(ModelVariant variant) async {
    if (variant == _active) return;

    final installed = await GemmaService.isInstalled(variant);
    if (!installed) {
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ModelSetupScreen(
            variant: variant,
            onDone: () => Navigator.of(context).pop(),
          ),
        ),
      );
      if (!await GemmaService.isInstalled(variant)) return;
    }

    await GemmaService.activate(variant);
    await SettingsService.setActiveVariant(variant);
    if (mounted) setState(() => _active = variant);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações')),
      body: _active == null
          ? const Center(child: CircularProgressIndicator())
          : RadioGroup<ModelVariant>(
              groupValue: _active,
              onChanged: (value) {
                if (value != null) _select(value);
              },
              child: ListView(
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: Text('Modelo ativo'),
                  ),
                  for (final variant in ModelVariant.values)
                    RadioListTile<ModelVariant>(
                      title: Text(variant.label),
                      subtitle: Text(variant.sizeLabel),
                      value: variant,
                    ),
                ],
              ),
            ),
    );
  }
}
