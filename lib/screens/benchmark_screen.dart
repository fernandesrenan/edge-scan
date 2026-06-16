import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../constants/prompts.dart';
import '../models/benchmark_result.dart';
import '../models/model_variant.dart';
import '../services/gemma_service.dart';
import '../widgets/loading_view.dart';
import '../widgets/result_card.dart';
import 'model_setup_screen.dart';

/// Runs the same prompt through both Gemma 4 E2B and E4B on the given
/// image and shows load time, inference time and output side by side.
class BenchmarkScreen extends StatefulWidget {
  const BenchmarkScreen({super.key, required this.imageBytes});

  final Uint8List imageBytes;

  @override
  State<BenchmarkScreen> createState() => _BenchmarkScreenState();
}

class _BenchmarkScreenState extends State<BenchmarkScreen> {
  Map<ModelVariant, bool>? _installed;
  bool _running = false;
  final List<BenchmarkRun> _results = [];

  @override
  void initState() {
    super.initState();
    _checkInstalled();
  }

  Future<void> _checkInstalled() async {
    final result = <ModelVariant, bool>{};
    for (final variant in ModelVariant.values) {
      result[variant] = await GemmaService.isInstalled(variant);
    }
    if (mounted) setState(() => _installed = result);
  }

  Future<void> _run() async {
    setState(() {
      _running = true;
      _results.clear();
    });
    for (final variant in ModelVariant.values) {
      final run = await GemmaService.askWithTiming(
        variant: variant,
        prompt: captionPrompt,
        imageBytes: widget.imageBytes,
      );
      if (!mounted) return;
      setState(() => _results.add(run));
    }
    if (mounted) setState(() => _running = false);
  }

  @override
  Widget build(BuildContext context) {
    final installed = _installed;

    return Scaffold(
      appBar: AppBar(title: const Text('Benchmark E2B vs E4B')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(widget.imageBytes, height: 200, fit: BoxFit.cover),
            ),
            const SizedBox(height: 16),
            if (installed == null)
              const LoadingView(message: 'Verificando modelos instalados...')
            else if (installed.values.any((value) => !value))
              _MissingModels(
                installed: installed,
                onChanged: _checkInstalled,
              )
            else if (!_running && _results.isEmpty)
              FilledButton(
                onPressed: _run,
                child: const Text('Executar benchmark'),
              )
            else ...[
              for (final run in _results) _BenchmarkResultCard(run: run),
              if (_running)
                LoadingView(
                  message:
                      'Executando ${ModelVariant.values[_results.length].label}...'
                      ' Isso pode levar vários minutos.',
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MissingModels extends StatelessWidget {
  const _MissingModels({required this.installed, required this.onChanged});

  final Map<ModelVariant, bool> installed;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Para comparar os dois modelos é preciso baixar ambos:',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        for (final entry in installed.entries)
          if (!entry.value)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FilledButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ModelSetupScreen(
                      variant: entry.key,
                      onDone: () {
                        Navigator.of(context).pop();
                        onChanged();
                      },
                    ),
                  ),
                ),
                child: Text('Baixar ${entry.key.label} (${entry.key.sizeLabel})'),
              ),
            ),
      ],
    );
  }
}

class _BenchmarkResultCard extends StatelessWidget {
  const _BenchmarkResultCard({required this.run});

  final BenchmarkRun run;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ResultCard(
        title: run.variant.label,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tempo de carregamento do modelo: ${run.loadTimeMs} ms'),
            Text('Tempo de inferência: ${run.inferenceTimeMs} ms'),
            const SizedBox(height: 8),
            Text(run.output),
          ],
        ),
      ),
    );
  }
}
