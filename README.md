# KIE Skills

Production skills adapted for [KIE API](https://kie.ai) via [`kie-media-cli`](../kie-media-cli) (`kie` CLI). Three skills covering image, video, and audio workflows on KIE models.

```
kie-generate            → generic image/video/audio via KIE (nano-banana, seedance, suno, elevenlabs)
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
| `kie-brandkit` | Create/extend brand kit, logo, palette, brandbook, mockups | `kie run google/nano-banana`, `brandkit.py` state |
| `kie-product-photoshoot` | Studio/lifestyle/hero/carousel product visuals | `kie run google/nano-banana` / `imagen4` with direct prompts |

## Usage Examples

```bash
# generate
kie models --category video --json
kie run google/nano-banana --prompt "cat in spacesuit" --wait --download ./out --json
kie cost google/nano-banana --prompt "cat" --json

# brandkit
# -> see kie-brandkit/SKILL.md workflow (state → intake → Brand Lock → palette/logo)

# product photoshoot
kie run google/nano-banana --prompt "studio product photo of black bottle, neutral bg" --image ./bottle.png --wait --download ./out --json
```

## Version

- `VERSION` file is source of truth (0.1.0).
- Each `SKILL.md` frontmatter `version:` must match.
- `kie-media-cli` version is independent (0.3.0).

## Tests

Smoke test via CLI:

```bash
kie models --search nano --json | jq
kie schema google/nano-banana --json | jq .fields[0]
kie run google/nano-banana --prompt "test" --dry-run --json
kie cost google/nano-banana --prompt "test" --json
```

## Related

- [`kie-media-cli`](../kie-media-cli) — KIE Media CLI (`kie`)
