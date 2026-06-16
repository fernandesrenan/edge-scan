import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../widgets/image_source_picker.dart';
import 'benchmark_screen.dart';
import 'caption_screen.dart';
import 'extraction_screen.dart';
import 'settings_screen.dart';
import 'vqa_screen.dart';

/// Home screen: pick a photo of a product or receipt, then choose what
/// to do with it.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Uint8List? _imageBytes;

  Future<void> _pickImage() async {
    final bytes = await pickImage(context);
    if (bytes != null) setState(() => _imageBytes = bytes);
  }

  @override
  Widget build(BuildContext context) {
    final imageBytes = _imageBytes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('EdgeScan'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Configurações',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              'Escaneie um produto ou um cupom fiscal',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (imageBytes != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.memory(imageBytes, height: 220, fit: BoxFit.cover),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.camera_alt_outlined),
              label: Text(imageBytes == null ? 'Escolher imagem' : 'Trocar imagem'),
            ),
            if (imageBytes != null) ...[
              const SizedBox(height: 24),
              _ActionCard(
                icon: Icons.description_outlined,
                title: 'Descrever',
                subtitle: 'Peça uma descrição detalhada da imagem',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CaptionScreen(imageBytes: imageBytes),
                  ),
                ),
              ),
              _ActionCard(
                icon: Icons.chat_outlined,
                title: 'Perguntar',
                subtitle: 'Faça uma pergunta sobre a imagem',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => VqaScreen(imageBytes: imageBytes),
                  ),
                ),
              ),
              _ActionCard(
                icon: Icons.receipt_long_outlined,
                title: 'Extrair dados',
                subtitle: 'Extraia loja, data, total e itens em JSON',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ExtractionScreen(imageBytes: imageBytes),
                  ),
                ),
              ),
              _ActionCard(
                icon: Icons.speed_outlined,
                title: 'Benchmark E2B vs E4B',
                subtitle: 'Compare os dois modelos com esta imagem',
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => BenchmarkScreen(imageBytes: imageBytes),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
