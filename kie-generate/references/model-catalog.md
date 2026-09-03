# KIE Model Catalog

Live source of truth is `kie models --json` (from `https://docs.kie.ai/llms.txt`). This file maps intent → model ID, not the database. Always verify with live registry before generation.

```bash
kie models --refresh --json | jq '.models[] | "\(.id) [\(.category)/\(.api)] \(.description)"'
kie models --search nano --json | jq
kie recommend image --json
kie recommend video --json
kie recommend audio --json
kie schema google/nano-banana --json | jq .fields
```

## Defaults (start here)

- **Image general:** `google/nano-banana` (fast/cheap), `google/imagen4` (high-fidelity)
- **Image edit:** `google/nano-banana-edit`, `flux-kontext` family
- **Video:** `bytedance/seedance-2` / `seedance-2-fast` (default serious), `veo3_fast` (cheap), `runway`
- **Audio music:** `suno` (customMode)
- **Audio TTS:** `elevenlabs/text-to-speech-turbo-2-5`
- **Upscale:** `topaz/image-upscale`

## How to pick

- Need brand identity/logo/palette/brandbook → use `kie-brandkit`, not this.
- Need product lifestyle/hero/banner → use `kie-product-photoshoot`.
- Otherwise pick from `kie models --search <task>` results, then `kie schema <model> --json` to confirm required fields.

## Categories

Registry entries have `category: image|video|audio`, `api: jobs|veo|runway|gpt4o|flux|suno`, `required`, `prompt_field`, `image_field`, `stale` (not in live catalog), `docUrl`.

```bash
kie models --category image --json
kie models --category video --search seedance --json
kie models --search edit --json        # finds nano-banana-edit, flux-kontext, etc (synonyms)
kie models --search tts --json         # TTS models
```

## Seed vs live

- Seed (`src/models.js` in kie-media-cli) has priority metadata (required fields, api).
- Live adds new models and marks missing seed models as `[stale]` — search for fresh alternative.
- Dedicated APIs (`suno`, `veo`, `flux`, `gpt4o`, `runway`) live outside market catalog, never marked stale, have `docUrl` to dedicated docs.

## Pricing

```bash
kie pricing --search nano-banana --json
kie cost google/nano-banana --prompt "cat" --json
```

`cost` is exact before spending; `pricing` is catalog. Both have `credits` + `usd` (~$0.005 per credit, but check live).
