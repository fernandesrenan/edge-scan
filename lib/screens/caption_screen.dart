import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../constants/prompts.dart';
import '../services/gemma_service.dart';
import '../services/settings_service.dart';
import '../widgets/loading_view.dart';
import '../widgets/result_card.dart';

/// Asks the model for a detailed description of the image.
class CaptionScreen extends StatefulWidget {
  const CaptionScreen({super.key, required this.imageBytes});

  final Uint8List imageBytes;

  @override
  State<CaptionScreen> createState() => _CaptionScreenState();
}

class _CaptionScreenState extends State<CaptionScreen> {
  late Future<String> _future;

  @override
  void initState() {
    super.initState();
    _future = _run();
  }

  Future<String> _run() async {
    final variant = await SettingsService.getActiveVariant();
    return GemmaService.ask(
      variant: variant,
      prompt: captionPrompt,
      imageBytes: widget.imageBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Descrever')),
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
            FutureBuilder<String>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Erro: ${snapshot.error}');
                }
                if (!snapshot.hasData) {
                  return const LoadingView(message: 'Analisando imagem...');
                }
                return ResultCard(
                  title: 'Descrição',
                  child: Text(snapshot.data!),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
