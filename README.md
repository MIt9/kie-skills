# KIE Skills

Production skills adapted for [KIE API](https://kie.ai) via [`kie-media-cli`](../kie-media-cli) (`kie` CLI). Three skills covering image, video, and audio workflows on KIE models.

```
kie-generate            → generic image/video/audio via KIE (dynamic via `kie recommend`)
kie-brandkit            → brand systems (palette, logo, typography, mockups, social, packaging) — lite port
kie-product-photoshoot  → product hero/lifestyle/carousel via KIE image models
```

## Install

### For agents (Claude Code / Codex / Cursor)

```bash
npx -y skills add /Users/d.bilukcha/work/kie-skills/kie-generate
npx -y skills add /Users/d.bilukcha/work/kie-skills/kie-brandkit
npx -y skills add /Users/d.bilukcha/work/kie-skills/kie-product-photoshoot
# or local copy via CLI setup:
kie setup --local
```

### Prerequisites

```bash
npm i -g kie-media-cli   # provides `kie` CLI
kie config --set-key $KIE_API_KEY
kie credits              # verify
kie models --refresh --json | jq .count
```

## Skills Detail

| Skill | Purpose | KIE CLI command |
|---|---|---|
| `kie-generate` | Generic image/video/audio generation, image-to-video, edit, upscale, TTS, music | `kie run <model> --prompt "..." --wait --download ./out --json` |
| `kie-brandkit` | Create/extend brand kit, logo, palette, brandbook, mockups | `kie recommend image`, `kie run <model>`, `brandkit.py` state |
| `kie-product-photoshoot` | Studio/lifestyle/hero/carousel product visuals | `kie recommend image`, `kie run <model>` with direct prompts |

## Usage Examples

```bash
# discover current recommended models
kie recommend image --json
kie models --category video --json

# generate (use model ID from `kie recommend`)
kie run <image-model> --prompt "cat in spacesuit" --wait --download ./out --json
kie cost <image-model> --prompt "cat" --json

# brandkit
# -> see kie-brandkit/SKILL.md workflow (state → intake → Brand Lock → palette/logo)

# product photoshoot
kie run <image-model> --prompt "studio product photo of black bottle, neutral bg" --image ./bottle.png --wait --download ./out --json
```

## Version

- `VERSION` file is source of truth (0.1.0).
- Each `SKILL.md` frontmatter `version:` must match.
- `kie-media-cli` version is independent (`>=0.3.1`).

## Tests

Validate skill metadata, reference links, and CLI smoke checks:

```bash
./scripts/validate-skills.sh
./scripts/sync-models.sh         # refresh model-catalog.md if not synced today
kie models --search image --json | jq
kie schema <model> --json | jq .fields[0]
kie run <model> --prompt "test" --dry-run --json
kie cost <model> --prompt "test" --json
```

## Related

- [`kie-media-cli`](../kie-media-cli) — KIE Media CLI (`kie`)
