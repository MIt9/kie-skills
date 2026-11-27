# Product Photoshoot Modes

Prompt templates and default CLI parameters for all 10 modes. Pick `<image-model>` via `kie recommend image --json` (`balanced` or `quality` tier) and `<edit-model>` via `kie models --search edit --json`. Always verify supported `aspect_ratio` and `image_field` values with `kie schema <model> --json` before running.

## 1. `product_shot`
- **Model:** `balanced` (or `quality`) tier from `kie recommend image --json`
- **Params:** `--set aspect_ratio=1:1 --set output_format=png`
- **Prompt:**
  `"studio product photo of <product>, neutral seamless background, soft diffused studio lighting, subtle contact shadow, 85mm lens, sharp focus, clean e-commerce catalog look, no text, no props"`

## 2. `lifestyle_scene`
- **Model:** `balanced` tier from `kie recommend image --json` (`--image <product>`)
- **Params:** `--set aspect_ratio=3:4`
- **Prompt:**
  `"lifestyle product photography: <product> placed naturally on <surface> in <setting>, warm natural window light, candid real-world atmosphere, shallow depth of field, 50mm lens, editorial color grade"`

## 3. `closeup_product_with_person`
- **Model:** `<edit-model>` from `kie models --search edit --json` (`--image <product>`)
- **Params:** `--set aspect_ratio=4:5` (or `3:4` if `4:5` unsupported)
- **Prompt:**
  `"close-up editorial shot of hands holding <product>, natural skin texture, partial frame, soft directional daylight, shallow DOF, 85mm macro, keep product label and proportions exact"`

## 4. `moodboard_pin`
- **Model:** `balanced` tier from `kie recommend image --json` (`--image <product>`)
- **Params:** `--set aspect_ratio=3:4` (or `2:3` if supported by schema)
- **Prompt:**
  `"Pinterest aesthetic flatlay featuring <product>, curated tactile props (<props>), linen and stone textures, soft morning shadows, cohesive warm palette, overhead composition"`

## 5. `hero_banner`
- **Model:** `quality` tier from `kie recommend image --json` (`--image <product>` if supported)
- **Params:** `--set aspect_ratio=16:9`
- **Prompt:**
  `"wide website hero banner: <product> positioned off-center with generous clean negative space on the left for headline text, minimalist architectural backdrop, soft rim light, crisp high-resolution commercial photography"`

## 6. `social_carousel`
- **Model:** `balanced` tier from `kie recommend image --json` (`--image <product>`)
- **Params:** `--set aspect_ratio=3:4` (or `1:1`), run N times (3–10 slides)
- **Prompt pattern:** keep consistent lighting/palette across slides while varying angle/context:
  - Slide 1 (hook): `"bold hero shot of <product>, <palette> backdrop, dramatic studio key light"`
  - Slide 2 (detail): `"macro detail shot of <product> texture and finish, crisp studio lighting"`
  - Slide 3 (context): `"lifestyle use of <product> in <setting>, warm natural light"`
- **Cost note:** multiply single-run `kie cost` output by slide count before confirming.

## 7. `ad_creative_pack`
- **Model:** `balanced` tier from `kie recommend image --json` (`--image <product>`)
- **Params:** `--set aspect_ratio=1:1` or `9:16` (stories/reels)
- **Prompt pattern:** generate 3–4 distinct visual angles (studio clean, bold color block, lifestyle action, splash/dynamic) keeping product identical.
- **Cost note:** multiply single-run `kie cost` output by variant count.

## 8. `virtual_model_tryout`
- **Model:** `<edit-model>` from `kie models --search edit --json` (`--image <product> --image <model_ref>` if model supports array `image_urls`)
- **Params:** `--set aspect_ratio=3:4`
- **Prompt:**
  `"fashion lookbook photo of model wearing <product>, natural posture, studio daylight, crisp fabric/material drape, keep product design, color, and details faithful to reference"`

## 9. `conceptual_product`
- **Model:** `balanced` or `quality` tier from `kie recommend image --json` (`--image <product>`)
- **Params:** `--set aspect_ratio=1:1`
- **Prompt:**
  `"conceptual CGI product photography: levitating <product> surrounded by <water splash / botanical elements / sculptural stone>, dark moody studio background, crisp rim lighting, hyperreal render, octane aesthetic"`

## 10. `restyle`
- **Model:** `<edit-model>` from `kie models --search edit --json` (`--image <existing_photo>`)
- **Params:** match original aspect ratio via `--set aspect_ratio=...`
- **Prompt:**
  `"restyle the existing product photo: replace background and lighting with <new setting and mood>, keep <product> geometry, label, and proportions completely unchanged"`
