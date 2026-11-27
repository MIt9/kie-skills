# KIE Model Catalog

Live source of truth is `kie models --json` (from `https://docs.kie.ai/llms.txt`). Never hardcode model IDs — query live recommendations and verify schema before generation.

```bash
kie models --refresh --json | jq '.models[] | "\(.id) [\(.category)/\(.api)] \(.description)"'
kie recommend image --json
kie recommend video --json
kie recommend audio --json
kie models --search <task> --json
kie schema <model> --json | jq .fields
```

## How to pick

- Need brand identity/logo/palette/brandbook → use `kie-brandkit`, not this.
- Need product lifestyle/hero/banner → use `kie-product-photoshoot`.
- General tasks → pick by `tier` (`balanced`, `quality`, `budget`) from `kie recommend <category> --json`, or search by capability with `kie models --search <task> --json` (`edit`, `upscale`, `tts`, `transcribe`, `vector`).
- Always run `kie schema <model> --json` to confirm required fields and enums.

## Categories

Registry entries have `category: image|video|audio`, `api: jobs|veo|runway|gpt4o|flux|suno`, `required`, `prompt_field`, `image_field`, `stale` (not in live catalog), `docUrl`.

```bash
kie models --category image --json
kie models --category video --json
kie models --search edit --json        # image-to-image / edit models
kie models --search tts --json         # TTS models
```

## Seed vs live

- Seed (`src/models.js` in kie-media-cli) has priority metadata (required fields, api).
- Live adds new models and marks missing seed models as `[stale]` — search for fresh alternative.
- Dedicated APIs (`suno`, `veo`, `flux`, `gpt4o`, `runway`) live outside market catalog, never marked stale, have `docUrl` to dedicated docs.

## Pricing

```bash
kie pricing --search <keyword> --json
kie cost <model> --prompt "cat" --json
```

`cost` is exact before spending; `pricing` is catalog. Both have `credits` + `usd` (~$0.005 per credit, but check live).

<!-- models:start -->
<!-- synced: 2026-11-27 -->

## Live Snapshot (synced: 2026-11-27)

### Image

| Family | Model ID | Tier | Price | Notes |
|---|---|---|---|---|
| nano-banana | `nano-banana-2-1` | balanced | 4–18 cr (per image) | Image generation by Nano Banana 2.1 |
| gpt-image | `gpt-image-2-6/flare-text-to-image` | quality | 36–5400 cr (per million tokens) | GPT Image 2.6 Flare - Text to Image |
| flux | `flux-3/klein-edit-image` | budget | 1.6–6.5 cr (per image) | FLUX 3 Klein Edit Image |
| seedream | `seedream/5-5-text-to-image` | balanced | 3.6–14.2 cr (per image) | High-quality photorealistic image generation powered by Seedream's advanced AI model |

### Video

| Family | Model ID | Tier | Price | Notes |
|---|---|---|---|---|
| bytedance-seedance | `bytedance/seedance-2-5` | balanced | 11.5–251 cr (per second) | Bytedance Seedance 2.5 |
| veo | `veo3` | quality | 5–370 cr (per video) | Google Veo 3 — high quality video with audio. Options: aspect_ratio (16:9/9:16/Auto), r... |
| kling | `kling-4.0/keyframe-to-video` | balanced | 28.5–99 cr (per second) | Generate a video from first, middle, and last keyframe images with Kling 4.0. Mention f... |
| hailuo | `hailuo/2-3-image-to-video-pro` | budget | 45–90 cr (per video) | Hailuo 2.3 Pro image-to-video. Options: duration ("6"/"10"), resolution (768P/1080P). |

### Audio

| Family | Model ID | Tier | Price | Notes |
|---|---|---|---|---|
| suno | `suno` | quality | 0–50 cr (per request) | Suno — music generation. model: V3_5/V4/V4_5/V4_5PLUS/V4_5ALL/V5/V5_5 (default V5). cus... |
| elevenlabs-text-to-dialogue | `elevenlabs/text-to-dialogue-v3` | budget | 14 cr (per 1000 characters) | Dialogue text-to-speech generation using elevenlabs/text-to-dialogue-v3 |
| google-gemini | `google/gemini-3-8-flash-tts` | - | check `kie cost` | Text-to-speech with Gemini 3.8 Flash. |
| nvidia-nemotron | `nvidia/nemotron-3-5-transcribe` | - | check `kie cost` | Transcribe speech to text with Nemotron 3.5 Transcribe, KIE hosted. Send a public audio... |
<!-- models:end -->
