---
version: 0.1.0
name: kie-product-photoshoot
description: |
  Generate brand-quality product images via KIE API (kie.ai) through kie CLI.
  Entry point for professional product visuals via KIE image models (nano-banana, imagen4).
  Use when: "product photo", "studio shot", "lifestyle image", "Pinterest pin",
  "hero/banner", "carousel", "ad creative", "virtual try-on", "model wearing",
  "person holding product", "closeup", "CGI product", "restyle", or any product
  brand creative. Modes: product_shot, lifestyle_scene, closeup_product_with_person,
  moodboard_pin, hero_banner, social_carousel, ad_creative_pack, virtual_model_tryout,
  conceptual_product, restyle. Uses KIE prompt + image inputs directly (no backend enhancer).
  NOT for: no-product text-to-image (use kie-generate), video (use kie-generate), brand systems (use kie-brandkit).
argument-hint: "[--mode <mode>] [--count N] [prompt]"
allowed-tools: Bash
---

# KIE Product Photoshoot

Brand-image generation via `kie` CLI image models. Adapted from `higgsfield-product-photoshoot` — same modes, but KIE direct prompting (no Higgsfield backend prompt enhancer). Uses `google/nano-banana`, `google/imagen4`, or `bytedance/seedream` with mode-specific prompt templates.

## Step 0 — Bootstrap

Before any other command:

1. If `kie` is not on `$PATH`, install it:
   ```bash
   npm i -g kie-media-cli
   ```
2. If `kie credits` fails with 401, ask for `KIE_API_KEY` (`kie config --set-key` or `export KIE_API_KEY=...`).

## UX Rules

1. Be concise. Print image URLs in final reply.
2. Detect language, respond in it. Mode names and CLI flags stay English.
3. Ask at most 4 short questions before submitting. Use labeled options, never open-ended.
4. Skip questions whose answer is obvious from context (uploaded image, prior turn).
5. Polling is silent. Wait until URLs ready, then deliver.
6. Cost awareness: `kie cost <model> --prompt ... --set <same params as run> --json` before real run if >$1 or >10% balance.

## Modes (same as Higgsfield)

| Mode | When user wants… | KIE model suggestion |
|---|---|---|
| `product_shot` | Product on neutral / studio / catalog background | `google/nano-banana` |
| `lifestyle_scene` | Product in real-world environment, hands, action | `google/nano-banana` + lifestyle prompt |
| `closeup_product_with_person` | Tight crop with hands / partial face | `google/nano-banana-edit` with reference |
| `moodboard_pin` | Vertical 2:3 Pinterest-native aesthetic | `google/nano-banana` `--set aspect_ratio=3:4` |
| `hero_banner` | Wide website / campaign header | `google/imagen4` `--set aspect_ratio=16:9` |
| `social_carousel` | 3–10 connected slides | repeat `kie run` with varied prompts |
| `ad_creative_pack` | Pack of static ad variants | `google/nano-banana` with variant prompts |
| `virtual_model_tryout` | Product worn by AI model | `google/nano-banana-edit` + model reference |
| `conceptual_product` | Surreal / CGI / levitating / splash | `google/nano-banana` with CGI prompt |

Backend does **not** assemble prompt — you write it. Use strong product photography vocabulary.

## Workflow

1. **Classify mode** from user request (default `product_shot` if unclear).
2. **Collect product image** if provided (`--image` local path or URL). For lifestyle/try-on, reference image is anchor.
3. **Pick model:** default `google/nano-banana`, high-fidelity `google/imagen4`. For edits with reference → `google/nano-banana-edit`.
4. **Build prompt** with mode template:

   - `product_shot`: `"studio product photo of <product>, neutral background, soft shadow, 85mm lens, octane render, 1:1"`
   - `lifestyle_scene`: `"lifestyle scene: <product> on wooden table in sunlit kitchen, hands holding, warm tones, shallow DOF, 3:4"`
   - `hero_banner`: `"hero banner: <product> centered, minimalist, negative space for text, 21:9, high resolution"`
   - Add `--set aspect_ratio`, `--set output_format=png` as needed.

5. **Validate:** `kie schema <model> --json` → check required, then `kie run <model> --prompt "..." --image ... --dry-run --json`.
6. **Estimate cost:** `kie cost <model> --prompt "..." --set <same params as run> --json` + `kie credits --json` → tell user, ask confirmation if >$1 or >10% balance.
7. **Generate:**
   ```bash
   kie run google/nano-banana --prompt "studio product photo of matte black bottle, neutral bg, soft shadow" --image ./product.png --wait --download ./out --json
   kie run google/imagen4 --prompt "hero banner: bottle, minimalist, 21:9" --wait --download ./out --json
   ```
8. **Deliver:** image URLs + one-line summary (model, cost, aspect). For packs, list each URL.

## Prompt templates (KIE)

No backend enhancer — you craft full prompt. Include:

- Product: exact name, color, material, shape
- Scene: background, surface, props, lighting
- Lens: 85mm, 35mm, macro, shallow DOF
- Style: studio, lifestyle, CGI, minimal, editorial
- Aspect: 1:1, 3:4, 16:9, 21:9
- Negative: avoid via phrasing ("no text, no hands, clean background")

Example:
```
"levitating matte black perfume bottle, dark studio background, rim light, water splash, CGI hyperreal, 1:1, octane"
```

## Reference docs

- `kie generate` for generic image tasks
- `kie models --search product --json` for alternative image models
- `kie schema <model> --json` for params
