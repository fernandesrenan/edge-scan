/// Available on-device Gemma 4 model variants.
enum ModelVariant {
  e2b(
    filename: 'gemma-4-E2B-it.litertlm',
    url:
        'https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm/resolve/main/gemma-4-E2B-it.litertlm',
    label: 'Gemma 4 E2B',
    sizeLabel: '2.4 GB',
  ),
  e4b(
    filename: 'gemma-4-E4B-it.litertlm',
    url:
        'https://huggingface.co/litert-community/gemma-4-E4B-it-litert-lm/resolve/main/gemma-4-E4B-it.litertlm',
    label: 'Gemma 4 E4B',
    sizeLabel: '4.3 GB',
  );

  const ModelVariant({
    required this.filename,
    required this.url,
    required this.label,
    required this.sizeLabel,
  });

  final String filename;
  final String url;
  final String label;
  final String sizeLabel;
}
