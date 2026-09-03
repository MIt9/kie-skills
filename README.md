# KIE Skills

Analog of [Higgsfield Skills](https://github.com/higgsfield-ai/skills) adapted for [KIE API](https://kie.ai) via [`kie-media-cli`](../kie-media-cli) (`kie` / `velsvisual` CLI). Three skills covering 90% of Higgsfield workflows on KIE models.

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
# or local copy:
kie setup --local   # if using velsvisual wrapper
```

### Prerequisites

```bash
npm i -g kie-media-cli   # provides `kie` and `velsvisual`
kie config --set-key $KIE_API_KEY
kie credits              # verify
kie models --refresh --json | jq .count
```

## Skills Detail

| Skill | Higgsfield source | KIE mapping | When to use |
|---|---|---|---|
| `kie-generate` | `higgsfield-generate` | `higgsfield generate create` → `kie run` / `kie generate create`; `model list` → `kie models --json`; `cost` → `kie cost` | any image/video/audio generation, image-to-video, edit, upscale, TTS, music |
| `kie-brandkit` | `higgsfield-brandkit` | `higgsfield generate create recraft/gpt_image_2` → `kie run google/nano-banana`; local `brandkit.py` state same | create/extend brand kit, logo, palette, brandbook, mockups |
| `kie-product-photoshoot` | `higgsfield-product-photoshoot` | backend prompt enhancer → direct KIE prompting on `google/nano-banana` / `imagen4` | studio/lifestyle/hero/carousel/ad pack product visuals |

## Scope matrix — what was ported and why rest skipped

| Higgsfield skill | Ported? | Reason |
|---|---|---|
| `higgsfield-generate` | ✅ `kie-generate` | core generation, 1:1 mapping, live registry |
| `higgsfield-brandkit` | ✅ `kie-brandkit` (lite) | palette/logo/mocks via KIE image models, local state same |
| `higgsfield-product-photoshoot` | ✅ `kie-product-photoshoot` | same modes, direct prompting (no backend enhancer) |
| `higgsfield-marketplace-cards` | ❌ | Higgsfield backend prompt templates not replicable on KIE; use `kie-generate` with manual prompts |
| `higgsfield-video-explainer` | ❌ | requires `explainer_video` assembler (Seed Audio + Gemini Omni) not on KIE |
| `higgsfield-websites` | ❌ | KIE has no website PaaS (`higgsfield website create/deploy`) |
| `higgsfield-youtube-thumbnail` | ❌ | thin wrapper over generate, covered by `kie-generate` |
| `higgsfield-soul-id` | ❌ | KIE has no Soul training; use `image-references` for identity |
| `higgsfield-game-generation` | ❌ | no KIE equivalent |

## Usage examples

```bash
# generate (Higgsfield parity)
kie model list --video --json
kie generate create google/nano-banana --prompt "cat in spacesuit" --wait --download ./out --json
kie cost google/nano-banana --prompt "cat" --json

# brandkit
# -> see kie-brandkit/SKILL.md workflow (state → intake → Brand Lock → palette/logo)

# product photoshoot
kie run google/nano-banana --prompt "studio product photo of black bottle, neutral bg" --image ./bottle.png --wait --download ./out --json
```

## Version

- `VERSION` file is source of truth (0.1.0).
- Each `SKILL.md` frontmatter `version:` must match.
- `kie-media-cli` version is independent (`0.3.0`).

## Tests

No automated tests for skills — smoke via CLI:

```bash
kie models --search nano --json | jq
kie schema google/nano-banana --json | jq .fields[0]
kie run google/nano-banana --prompt "test" --dry-run --json
kie cost google/nano-banana --prompt "test" --json
```

## Related

- [`kie-media-cli`](../kie-media-cli) — KIE CLI analog of Higgsfield CLI
- [`higgsfield` CLI](https://github.com/higgsfield-ai/cli) — original inspiration, Go binary
- Original skills: https://github.com/higgsfield-ai/skills
