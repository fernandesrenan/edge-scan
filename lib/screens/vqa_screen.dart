import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../services/gemma_service.dart';
import '../services/settings_service.dart';
import '../widgets/loading_view.dart';
import '../widgets/result_card.dart';

/// Lets the user ask a free-form question about the image.
class VqaScreen extends StatefulWidget {
  const VqaScreen({super.key, required this.imageBytes});

  final Uint8List imageBytes;

  @override
  State<VqaScreen> createState() => _VqaScreenState();
}

class _VqaScreenState extends State<VqaScreen> {
  final _controller = TextEditingController();
  Future<String>? _future;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _ask() {
    final question = _controller.text.trim();
    if (question.isEmpty) return;
    setState(() {
      _future = _run(question);
    });
  }

  Future<String> _run(String question) async {
    final variant = await SettingsService.getActiveVariant();
    return GemmaService.ask(
      variant: variant,
      prompt: '$question\n\nResponda em português.',
      imageBytes: widget.imageBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perguntar')),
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
            TextField(
              controller: _controller,
              decoration: const InputDecoration(
                labelText: 'Sua pergunta',
                hintText: 'Ex: Esse produto contém glúten?',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => _ask(),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _ask, child: const Text('Perguntar')),
            const SizedBox(height: 16),
            if (_future != null)
              FutureBuilder<String>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text('Erro: ${snapshot.error}');
                  }
                  if (!snapshot.hasData) {
                    return const LoadingView(message: 'Pensando...');
                  }
                  return ResultCard(
                    title: 'Resposta',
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
