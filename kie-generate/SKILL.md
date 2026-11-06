---
version: 0.1.0
name: kie-generate
description: |
  Generate images/videos/audio via KIE API (kie.ai) through kie CLI (kie-media-cli). Defaults:
  google/nano-banana for image, bytedance/seedance-2 for video, suno for music, elevenlabs for TTS.
  Use when: "generate an image", "make a video", "animate this photo", "image-to-video",
  "edit image", "upscale", "make music", "text-to-speech", "create audio", "text-to-image".
  Supports generic generation and cost-aware workflows. Chain with kie-brandkit for brand systems.
  NOT for: brandbooks (use kie-brandkit), product photoshoots (use kie-product-photoshoot),
  3D meshes (use kie-3d if available). For Higgsfield models, use higgsfield-generate.
argument-hint: "[prompt] [--model <name>] [--image <path-or-url>]"
allowed-tools: Bash
---

# KIE Generate

Submit jobs to any KIE model. Wraps the `kie` CLI (`kie-media-cli`). Covers generic image/video/audio generation with live registry and cost estimation.

## Step 0 — Bootstrap

Before any other command:

1. If `kie` is not on `$PATH`, install it:
   ```bash
   npm i -g kie-media-cli
   # or local: npm install -g ./kie-media-cli
   ```
2. If `kie credits` fails with `401` / `Not authenticated`, ask for `KIE_API_KEY`:
   ```bash
   export KIE_API_KEY=your_key   # from https://kie.ai/api-key
   # or
   kie config --set-key your_key
   kie credits   # verify
   ```
   Never invent a key. Ask user and wait.

## UX Rules

1. Be concise. No raw IDs, no JSON dumps in chat. Print media URL for generated assets.
2. No internal jargon. Don't narrate "calling kie cost", "polling job".
3. Detect user's language from first message and reply in it. Technical args (`--prompt`, `--aspect_ratio`) stay English.
4. Don't batch-ask. Pick sane default model and ask one thing at a time only if genuinely missing.
5. Pass `--wait --download ./out --json` to `kie run` so command blocks until done and prints result URL. Avoid two-step `run` → `wait` unless user asks.
6. Always use `--json` for machine-readable output (`taskId`, `state`, `urls`, `tracks`).
7. Cost awareness: before real `run` (not `--dry-run`), estimate via `kie cost` and ask confirmation if >$1 or >10% balance — see Cost section.

## Discovery guardrail

When looking for a KIE feature/model, do not rely only on memory or `--help`. First run unfiltered model list, then inspect likely IDs. If user says model exists but search returns no results, trust signal and verify with full list.

Models are live — never invent IDs. Source of truth is `kie models --json` (live registry from `docs.kie.ai/llms.txt`). Workflows are patterns over models, discover with `kie workflow list`.

## Workflow — generic generation

1. **Pick a model.** Start with core defaults unless brief clearly needs specialist:

   - **google/nano-banana** → default image (fast, cheap, text-to-image, edits via `google/nano-banana-edit`)
   - **bytedance/seedance-2** → default video (serious motion, cinematic, image-to-video, 4–15s)
   - **suno** → default music (customMode, style/title required)
   - **elevenlabs/text-to-speech-turbo-2-5** → default TTS

   **Image:**
   - Complete brand identity/logo/palette/brandbook → use `kie-brandkit` instead.
   - Product lifestyle/hero/banner → use `kie-product-photoshoot` instead.
   - Cinematic still → seedance image or nano-banana with cinematic prompt.
   - Editing / inpaint / remix → `google/nano-banana-edit` or `flux-kontext`.
   - Fast cheap iteration → `google/nano-banana`.
   - Upscale → `topaz/image-upscale`.
   - **Default for everything else → google/nano-banana.** For high-fidelity, try `google/imagen4`.

   **Video:**
   - All-purpose serious video (multi-shot, motion-heavy, image-to-video) → `bytedance/seedance-2` / `seedance-2-fast`.
   - Cheap clean shot → `veo3_fast` / `runway`.
   - Single image animation → `veo3_fast --image ./first.png`.

   **Audio:**
   - Default music → `suno` (requires `--prompt`, optional `--set customMode=true --set style --set title`).
   - TTS → `elevenlabs/text-to-speech-turbo-2-5` with `--prompt "text"`.
   - Sound effects → `suno` or dedicated audio model if listed.

   For actual model ID to pass to `kie run`, run `kie models --json | jq` and `kie recommend image|video|audio --json`. See `references/model-catalog.md`.

2. **Discovery before generation (mandatory).**
   ```bash
   kie models --refresh --json              # update live registry (once per session)
   kie models --search <task> --json        # search by id/description (synonyms: edit=image-to-image)
   kie schema <model> --json                # exact input fields, enums, defaults
   kie cost <model> --prompt "..." --set resolution=720p --set duration=5 --json   # same --set params as the real run; pricing.total = full price
   ```
   `--search` understands synonyms and ignores case/hyphens: `edit` finds `nano-banana-edit`, `gpt-image-2-image-to-image`, `remix`; `tts`/`озвучка` finds TTS models.

3. **Validate quickly.** If unsure of params, run `kie schema <model> --json` once and pass only needed. Schema defines `prompt_field`, `image_field`, required fields, enums, defaults. Server returns 422 for invalid values — cheaper to validate first.

4. **Submit and wait in one shot.**
   ```bash
   kie run google/nano-banana --prompt "neon city at dusk" --wait --download ./out --json
   kie run veo3_fast --prompt "cat waving" --image ./cat.png --wait --download ./out --json
   kie run suno --prompt "song about autumn" --set customMode=true --set style="indie rock" --set title="Autumn" --wait --download ./out --json
   ```
   Tunables: `--timeout 10m` (default 600s), `--interval 5s` (understands `10m`/`30s`), `--wait --download ./out` downloads immediately (URLs expire ~24h).

5. **Deliver.** Send primary result URL plus one-line summary (model, credits/$, duration if video). Do not surface internal job IDs unless user asks.

To inspect or rerun later, `kie generate list --json` (local history) and `kie status <taskId> --json` / `kie wait <taskId> --json` work for retrospection.

For hierarchical syntax, `kie` also supports `kie model list --video --json`, `kie generate create <model> --prompt ... --wait`, `kie generate cost <model> --prompt ...`, `kie workflow list` — see `kie --help`.

## Media flags (KIE)

| Flag | Purpose | Notes |
|---|---|---|
| `--prompt "text"` | prompt | always via prompt_field (model decides name, CLI maps) |
| `--image <path-or-url>` | single image | repeatable if model accepts list (`image_urls`); local path auto-uploaded |
| `--set key=value` | any model field | value parsed as JSON (`true`, `5`, `["a"]`) else string; local file paths auto-uploaded in any field (`first_frame_url=./a.png`) |
| `--json-input '{"k":1}'` | raw JSON | merged on top of built input |
| `--api jobs|veo|runway|gpt4o|flux|suno` | override API type | for models outside registry |

Each `--image` accepts local path (auto-uploaded via `https://kieai.redpandaai.co/api/file-stream-upload`) or remote URL (`https://`, `asset://`, `data:`). For array fields, use repeated `--image` or `--set reference_image_urls='["./a.png"]'`. Always validate via `kie schema <model> --json` for exact field names (`image_url` vs `image_urls` vs `first_frame_url`).

## Common params

Flags pass through to model schema. Use `kie schema <model> --json` to discover.

```bash
kie run google/nano-banana --prompt "neon city" --set aspect_ratio=16:9 --set resolution=2k --wait --json
kie run google/nano-banana-edit --prompt "change background to forest" --image ./photo.png --wait --json
kie run elevenlabs/text-to-speech-turbo-2-5 --prompt "Hello world" --wait --json
```

For machine-readable, always add `--json`. With `--wait --json` you get final job object; without `--wait` you get `taskId` for `kie status`/`kie wait`.

## Cost awareness (mandatory before real run)

Before each real `kie run` (not `--dry-run`), do:

1. `kie cost <model> --prompt ... --image ... --set resolution=... --set duration=... --json` → credits + $ (live pricing, `~` means approximate by description). Pass the **same** `--set` params you will give to `kie run`: price depends on resolution/quality and on video input, and without them `kie cost` may return another variant (e.g. 4K instead of 720p).
2. Read the amount to charge: if `pricing.total` is present (per-second pricing, video) use it; otherwise use `pricing.credits`/`pricing.usd`. The headline `credits / per second` line is a rate, not the total.
3. `kie credits --json` → balance.
4. Tell user: model, key params (resolution, duration), estimated cost in credits and $, remaining balance and % spent.
5. Ask confirmation if estimate >$1 or >10% balance.
6. For dry validation, use `kie run <model> --prompt ... --dry-run --json` (no credits spent).

See `references/troubleshooting.md` for error codes (401 key, 402 credits, 422 validation, 429 rate limit, 451 image fetch, 455 maintenance, 501 generation failed).

## Reference docs

Load on demand:

- `references/model-catalog.md` — picking right KIE model
- `references/media-inputs.md` — media flag details, auto-upload
- `references Workflows` — `references/workflows.md` — image-to-video, edit, upscale, TTS patterns
- `references/prompt-engineering.md` — prompt tips
- `references/troubleshooting.md` — errors, 422 fixes, stale models
- `references/cost.md` — pricing, credits, cost examples
