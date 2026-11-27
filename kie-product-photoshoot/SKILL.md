---
version: 0.1.0
name: kie-product-photoshoot
description: |
  Generate brand-quality product images via KIE API (kie.ai) through kie CLI.
  Selects current image/edit models dynamically via `kie recommend image` and `kie models --search`.
  Use when: "product photo", "studio shot", "lifestyle image", "Pinterest pin",
  "hero/banner", "carousel", "ad creative", "virtual try-on", "model wearing",
  "person holding product", "closeup", "CGI product", "restyle", or any product
  brand creative. Modes: product_shot, lifestyle_scene, closeup_product_with_person,
  moodboard_pin, hero_banner, social_carousel, ad_creative_pack, virtual_model_tryout,
  conceptual_product, restyle. Uses KIE prompt + image inputs directly (no backend enhancer).
  NOT for: no-product text-to-image (use kie-generate), video (use kie-generate), brand systems (use kie-brandkit).
argument-hint: "[--mode <mode>] [--count N] [prompt]"
allowed-tools: Read, Bash
---

# KIE Product Photoshoot

Brand-image generation via `kie` CLI image models. Adapted from `higgsfield-product-photoshoot` — same modes, but KIE direct prompting (no Higgsfield backend prompt enhancer). Picks current models dynamically via `kie recommend image --json` and `kie models --search edit --json` with mode-specific prompt templates.

## Step 0 — Bootstrap

Before any other command:

1. If `kie` is not on `$PATH`, install it:
   ```bash
   npm i -g kie-media-cli
   ```
2. If `kie credits` fails with 401, ask for `KIE_API_KEY` (`kie config --set-key` or `export KIE_API_KEY=...`).
3. Check model freshness once per day: if `./scripts/sync-models.sh` exists, run it; otherwise if `~/.kie-media/models-cache.json` is missing or not from today, run `kie models --refresh --json >/dev/null`. Pick the current image/edit model via `kie recommend image --json` or `kie models --search edit --json` (never hardcode model IDs).

## UX Rules

1. Be concise. Print local file path (from `--download`) and image URLs in final reply.
2. Detect language, respond in it. Mode names, prompts, and CLI flags stay English.
3. Don't batch-ask. Pick sane defaults from mode and ask one thing at a time only if genuinely missing (e.g. product image for try-on/edit).
4. Skip questions whose answer is obvious from context (uploaded image, prior turn).
5. Polling is silent. Wait until URLs ready, then deliver.
6. Cost awareness: `kie cost <model> --prompt ... --image ... --set <same params as run> --json` before real run. Use `pricing.total` when present and multiply by `--count` for packs/carousels; confirm if >$1 or >10% balance.

## Modes (same as Higgsfield)

| Mode | When user wants… | Model selection (`kie recommend image` / `--search`) |
|---|---|---|
| `product_shot` | Product on neutral / studio / catalog background | `balanced` tier image model |
| `lifestyle_scene` | Product in real-world environment, hands, action | `balanced` tier image model + lifestyle prompt |
| `closeup_product_with_person` | Tight crop with hands / partial face | `edit` model (`--search edit`) with reference |
| `moodboard_pin` | Vertical 2:3 Pinterest-native aesthetic | `balanced` tier `--set aspect_ratio=3:4` |
| `hero_banner` | Wide website / campaign header | `quality` tier `--set aspect_ratio=16:9` |
| `social_carousel` | 3–10 connected slides | repeat `kie run` with varied prompts |
| `ad_creative_pack` | Pack of static ad variants | `balanced` tier with variant prompts |
| `virtual_model_tryout` | Product worn by AI model | `edit` model (`--search edit`) + model reference |
| `conceptual_product` | Surreal / CGI / levitating / splash | `balanced` or `quality` tier with CGI prompt |
| `restyle` | Restyle existing product photo (lighting, backdrop, mood) | `edit` model (`--search edit`) |

Backend does **not** assemble prompt — you write it. Use strong product photography vocabulary.

## Workflow

1. **Classify mode** from user request (default `product_shot` if unclear).
2. **Collect product image** if provided (`--image` local path or URL). For lifestyle/try-on, reference image is anchor.
3. **Pick model dynamically:** run `kie recommend image --json` (`balanced` for fast/standard, `quality` for hero banners). For edits/try-on/restyle with reference → `kie models --search edit --json`.
4. **Build prompt** using mode template (see `references/modes.md` for all 10 modes):

   - `product_shot`: `"studio product photo of <product>, neutral background, soft shadow, 85mm lens, octane render"` + `--set aspect_ratio=1:1`
   - `lifestyle_scene`: `"lifestyle scene: <product> on wooden table in sunlit kitchen, hands holding, warm tones, shallow DOF"` + `--set aspect_ratio=3:4`
   - `hero_banner`: `"hero banner: <product> centered, minimalist, negative space for text, high resolution"` + `--set aspect_ratio=16:9`
   - Check supported `aspect_ratio` values via `kie schema <model> --json`; add `--set output_format=png` as needed.

5. **Validate:** `kie schema <model> --json` → check required/enums, then `kie run <model> --prompt "..." --image ... --dry-run --json`.
6. **Estimate cost:** `kie cost <model> --prompt "..." --image ... --set <same params as run> --json` + `kie credits --json`. Use `pricing.total` if present, multiply by `--count` for packs/carousels; confirm if >$1 or >10% balance.
7. **Generate:**
   ```bash
   kie run <image-model> --prompt "studio product photo of matte black bottle, neutral bg, soft shadow" --image ./product.png --set aspect_ratio=1:1 --wait --download ./out --json
   kie run <quality-image-model> --prompt "hero banner: bottle, minimalist, negative space for text" --set aspect_ratio=16:9 --wait --download ./out --json
   ```
8. **Deliver:** local file paths + image URLs + one-line summary (model, cost, aspect). For packs, list each URL.

## Prompt templates (KIE)

No backend enhancer — you craft full prompt. Include:

- Product: exact name, color, material, shape
- Scene: background, surface, props, lighting
- Lens: 85mm, 35mm, macro, shallow DOF
- Style: studio, lifestyle, CGI, minimal, editorial
- Aspect: pass via `--set aspect_ratio=...` (`1:1`, `3:4`, `16:9`, etc. — verify enum in `kie schema`)
- Negative: avoid via phrasing ("no text, no hands, clean background")

Example:
```
"levitating matte black perfume bottle, dark studio background, rim light, water splash, CGI hyperreal, octane"
```

## Reference docs

- `references/modes.md` — prompt templates and `--set` defaults for all 10 modes
- `kie generate` for generic image tasks
- `kie models --search product --json` for alternative image models
- `kie schema <model> --json` for params
