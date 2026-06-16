import 'package:shared_preferences/shared_preferences.dart';

import '../models/model_variant.dart';

/// Persists the user's chosen Gemma model variant (E2B/E4B).
class SettingsService {
  static const _variantKey = 'model_variant';

  static Future<ModelVariant> getActiveVariant() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_variantKey);
    return ModelVariant.values.firstWhere(
      (variant) => variant.name == value,
      orElse: () => ModelVariant.e2b,
    );
  }

  static Future<void> setActiveVariant(ModelVariant variant) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_variantKey, variant.name);
  }
}
