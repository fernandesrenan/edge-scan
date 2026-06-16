import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../constants/prompts.dart';
import '../models/receipt_data.dart';
import '../services/gemma_service.dart';
import '../services/settings_service.dart';
import '../widgets/loading_view.dart';
import '../widgets/result_card.dart';

/// Asks the model to extract structured data as JSON and renders it,
/// falling back to raw text if parsing fails.
class ExtractionScreen extends StatefulWidget {
  const ExtractionScreen({super.key, required this.imageBytes});

  final Uint8List imageBytes;

  @override
  State<ExtractionScreen> createState() => _ExtractionScreenState();
}

class _ExtractionScreenState extends State<ExtractionScreen> {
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
      prompt: extractionPrompt,
      imageBytes: widget.imageBytes,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Extrair dados')),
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
                  return const LoadingView(message: 'Extraindo dados...');
                }
                return _buildResult(snapshot.data!);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(String raw) {
    final json = _tryParseJson(raw);
    if (json == null) {
      return ResultCard(
        title: 'Resposta (não foi possível interpretar como JSON)',
        child: Text(raw),
      );
    }

    final receipt = ReceiptData.fromJson(json);
    return ResultCard(
      title: 'Dados extraídos',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Loja: ${receipt.store ?? '-'}'),
          Text('Data: ${receipt.date ?? '-'}'),
          Text('Total: ${receipt.total?.toStringAsFixed(2) ?? '-'}'),
          const SizedBox(height: 8),
          const Text('Itens:'),
          for (final item in receipt.items)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Text(
                '- ${item.name}${item.price != null ? ' (${item.price!.toStringAsFixed(2)})' : ''}',
              ),
            ),
          if (receipt.items.isEmpty) const Padding(
            padding: EdgeInsets.only(left: 8, top: 2),
            child: Text('-'),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic>? _tryParseJson(String raw) {
    var text = raw.trim();
    // Strip markdown code fences (```json ... ``` or ``` ... ```).
    final fenceMatch = RegExp(r'```(?:json)?\s*([\s\S]*?)```').firstMatch(text);
    if (fenceMatch != null) {
      text = fenceMatch.group(1)!.trim();
    }

    final start = text.indexOf('{');
    final end = text.lastIndexOf('}');
    if (start == -1 || end == -1 || end < start) return null;
    text = text.substring(start, end + 1);

    try {
      final decoded = jsonDecode(text);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }
}
