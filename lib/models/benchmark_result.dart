import 'model_variant.dart';

/// Result of running a single prompt through one model variant,
/// used by the benchmark screen to compare E2B vs E4B.
class BenchmarkRun {
  BenchmarkRun({
    required this.variant,
    required this.loadTimeMs,
    required this.inferenceTimeMs,
    required this.output,
  });

  final ModelVariant variant;

  /// Time to ensure the model is loaded/active (0 if it was already warm).
  final int loadTimeMs;

  /// Time to create a session and generate the response.
  final int inferenceTimeMs;

  final String output;
}
