import 'dart:typed_data';

import 'package:flutter_gemma/flutter_gemma.dart';

import '../models/benchmark_result.dart';
import '../models/model_variant.dart';

/// Wraps `flutter_gemma` to install, switch between and run Gemma 4
/// E2B/E4B models on-device.
class GemmaService {
  GemmaService._();

  static InferenceModel? _model;
  static ModelVariant? _loadedVariant;

  static String? get _hfToken {
    const token = String.fromEnvironment('HUGGINGFACE_TOKEN');
    return token.isEmpty ? null : token;
  }

  /// Must be called once at app startup.
  static Future<void> initialize() async {
    await FlutterGemma.initialize(
      huggingFaceToken: _hfToken,
      maxDownloadRetries: 10,
    );
  }

  static Future<bool> isInstalled(ModelVariant variant) {
    return FlutterGemma.isModelInstalled(variant.filename);
  }

  /// Downloads [variant] and sets it as the active model.
  /// [onProgress] receives values from 0 to 100.
  static Future<void> download(
    ModelVariant variant,
    void Function(int progress) onProgress,
  ) async {
    await FlutterGemma.installModel(
      modelType: ModelType.gemma4,
      fileType: ModelFileType.litertlm,
    ).fromNetwork(variant.url, token: _hfToken).withProgress(onProgress).install();
  }

  /// Makes [variant] the active model. Assumes it is already downloaded.
  static Future<void> activate(ModelVariant variant) async {
    if (_loadedVariant == variant) return;
    await FlutterGemma.installModel(
      modelType: ModelType.gemma4,
      fileType: ModelFileType.litertlm,
    ).fromNetwork(variant.url, token: _hfToken).install();
    await _model?.close();
    _model = null;
    _loadedVariant = null;
  }

  static Future<InferenceModel> _ensureModel(ModelVariant variant) async {
    if (_model != null && _loadedVariant == variant) return _model!;
    await activate(variant);
    // The GPU delegate crashes natively (SIGSEGV in libLiteRtLm.so's
    // ThreadPool) during Gemma 4 multimodal inference on this device's
    // Adreno 619, so both variants run on CPU. The vision encoder always
    // resizes images to ~2394 patches regardless of input size (close to
    // this model's max_num_patches of 2520), so maxTokens must be large
    // enough to cover that prefill plus prompt and response.
    _model = await FlutterGemma.getActiveModel(
      maxTokens: 2048,
      preferredBackend: PreferredBackend.cpu,
      supportImage: true,
      maxNumImages: 1,
    );
    _loadedVariant = variant;
    return _model!;
  }

  /// Sends a single-turn prompt with an image and returns the model's
  /// text response.
  static Future<String> ask({
    required ModelVariant variant,
    required String prompt,
    required Uint8List imageBytes,
  }) async {
    final model = await _ensureModel(variant);
    final chat = await model.createChat(
      supportImage: true,
      modelType: ModelType.gemma4,
    );
    await chat.addQueryChunk(
      Message.withImage(text: prompt, imageBytes: imageBytes, isUser: true),
    );
    final response = await chat.generateChatResponse();
    return switch (response) {
      TextResponse(token: final text) => text,
      _ => response.toString(),
    };
  }

  /// Same as [ask], but also measures model load time and inference time
  /// for the benchmark screen.
  static Future<BenchmarkRun> askWithTiming({
    required ModelVariant variant,
    required String prompt,
    required Uint8List imageBytes,
  }) async {
    final loadStopwatch = Stopwatch()..start();
    final model = await _ensureModel(variant);
    loadStopwatch.stop();

    final inferenceStopwatch = Stopwatch()..start();
    final chat = await model.createChat(
      supportImage: true,
      modelType: ModelType.gemma4,
    );
    await chat.addQueryChunk(
      Message.withImage(text: prompt, imageBytes: imageBytes, isUser: true),
    );
    final response = await chat.generateChatResponse();
    inferenceStopwatch.stop();

    final text = switch (response) {
      TextResponse(token: final token) => token,
      _ => response.toString(),
    };

    return BenchmarkRun(
      variant: variant,
      loadTimeMs: loadStopwatch.elapsedMilliseconds,
      inferenceTimeMs: inferenceStopwatch.elapsedMilliseconds,
      output: text,
    );
  }
}
