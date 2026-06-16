import 'package:flutter/material.dart';

import '../models/model_variant.dart';
import '../services/gemma_service.dart';

/// Shown when the selected model variant hasn't been downloaded yet.
/// Downloads it from Hugging Face and calls [onDone] when ready.
class ModelSetupScreen extends StatefulWidget {
  const ModelSetupScreen({super.key, required this.variant, required this.onDone});

  final ModelVariant variant;
  final VoidCallback onDone;

  @override
  State<ModelSetupScreen> createState() => _ModelSetupScreenState();
}

class _ModelSetupScreenState extends State<ModelSetupScreen> {
  int? _progress;
  String? _error;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EdgeScan')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Baixar ${widget.variant.label}',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Tamanho aproximado: ${widget.variant.sizeLabel}. '
                'O modelo é baixado uma vez e fica salvo no dispositivo.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              if (_progress != null) ...[
                LinearProgressIndicator(value: _progress! / 100),
                const SizedBox(height: 8),
                Text('$_progress%'),
                const SizedBox(height: 24),
              ],
              if (_error != null) ...[
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
              ],
              if (_progress == null)
                FilledButton(
                  onPressed: _startDownload,
                  child: const Text('Baixar modelo'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _startDownload() async {
    setState(() {
      _progress = 0;
      _error = null;
    });
    try {
      await GemmaService.download(widget.variant, (progress) {
        if (mounted) setState(() => _progress = progress);
      });
      widget.onDone();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _progress = null;
        _error = 'Falha ao baixar o modelo: $e';
      });
    }
  }
}
