# KIE Prompt Engineering

## General

- Be specific: subject + action + style + lighting + composition + aspect ratio.
- Use `kie schema <model> --json` to see prompt limits (e.g. `maxLength`).
- For edits, describe **what to change**, not what to keep: "replace background with forest, keep person exactly same, cinematic light".

## Image (text-to-image / edit)

Good:
```
"ginger cat in a spacesuit, cinematic, soft light, 35mm, shallow depth of field"
"minimalist logo for coffee brand, flat vector, warm palette, clean typography"
```

Avoid: vague "make it nice", too many contradictory styles.

## Video (text-to-video / image-to-video)

Include motion: camera move + subject action + duration hint.

```
"slow camera push through forest clearing at dawn, volumetric light, 5s, 16:9"
"drone shot over mountain valley at sunrise, cinematic, 4k"
```

For image-to-video, reference image is first frame — prompt should describe **motion from that frame**.

## Audio (music, TTS)

Custom-mode music models typically require `style` + `title` (verify with `kie schema <music-model> --json`):
```
--prompt "song about an autumn city" --set style="indie rock, female vocal" --set title="Autumn" --set customMode=true
```

TTS: keep prompt short, natural punctuation, specify language implicitly by text.

## Troubleshooting prompts

- 422 validation: check `kie schema <model> --json` for required fields, enums (`aspect_ratio` values).
- 451 image fetch failed: re-upload via `kie upload ./file` or check file exists.
- If model ignores prompt, add `--set` with specific field from schema (e.g. `negative_prompt`).
