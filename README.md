# EdgeScan

EdgeScan is a Flutter (Android) showcase app for [Gemma 4](https://ai.google.dev/gemma/docs/core/model_card_4)
running fully **on-device** via [`flutter_gemma`](https://pub.dev/packages/flutter_gemma) and
Google's LiteRT-LM runtime — no cloud calls, no API keys at runtime.

The app is a "smart product/receipt scanner": point the camera at a product or
a receipt and:

- **Descrever** — get a detailed description of the photo
- **Perguntar** — ask a free-form question about it (visual Q&A)
- **Extrair dados** — extract structured data (store, date, total, items) as JSON
- **Benchmark** — run the same prompt on both **Gemma 4 E2B** and **E4B** and
  compare load time, inference time and output quality side by side

## Requirements

- Flutter SDK `^3.11.5` (Dart 3.11+)
- Android device or emulator, **Android 7.0 (API 24)+**
- A Hugging Face account with a [user access token](https://huggingface.co/settings/tokens)
  (used to download the Gemma 4 model files)

The on-device models are large:

| Variant | Size |
| --- | --- |
| Gemma 4 E2B | ~2.4 GB |
| Gemma 4 E4B | ~4.3 GB |

Both are downloaded on first run (or when switching variants in Settings) and
cached locally. The Benchmark screen requires both variants to be downloaded.

## Setup

1. Install dependencies:

   ```bash
   flutter pub get
   ```

2. Get a Hugging Face token at https://huggingface.co/settings/tokens
   (a read token is enough).

3. Run the app, passing the token via `--dart-define`:

   ```bash
   flutter run --dart-define=HUGGINGFACE_TOKEN=hf_xxxxxxxxxxxxxxxxxxxx
   ```

   The Gemma 4 E2B/E4B model files used by this app
   ([litert-community/gemma-4-E2B-it-litert-lm](https://huggingface.co/litert-community/gemma-4-E2B-it-litert-lm),
   [litert-community/gemma-4-E4B-it-litert-lm](https://huggingface.co/litert-community/gemma-4-E4B-it-litert-lm))
   are not gated, so the app works even without a token — but passing one
   avoids download rate limits and is required if you swap in a gated model.

On first launch, EdgeScan downloads the active model variant (E2B by default)
with a progress bar. You can switch to E4B (or back) from the settings screen
— if the chosen variant isn't downloaded yet, you'll be prompted to download it.

## Notes / limitations

- Android only.
- Inference runs on CPU (`PreferredBackend.cpu`). The GPU delegate caused a
  native crash (SIGSEGV in `libLiteRtLm.so`'s thread pool) during Gemma 4
  multimodal inference on the Adreno 619 (Moto G82), so CPU is used for
  reliability across devices.
- JSON extraction is prompt-based (no native function calling). If the model's
  output isn't valid JSON, the raw text is shown instead.
- E4B requires significantly more RAM than E2B. On a Moto G82 (Android 13),
  E4B consistently crashes the app during decode-graph compilation right
  after a successful prefill, regardless of `maxTokens` — this 4.3GB model
  doesn't fit in the RAM available on this mid-range device. E2B works
  reliably on the same device, at roughly 2-7 minutes per response depending
  on prompt and output length.

## License

MIT — see [LICENSE](LICENSE).
