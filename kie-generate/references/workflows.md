# KIE Workflows (Patterns over Models)

KIE has no server-side workflows like Higgsfield `draw_to_video`/`reframe`. Instead use model patterns. Discover via `kie workflow list` (local) and `kie schema <model>`.

```bash
kie workflow list --json
kie workflow get image-to-video --json
kie models --search seedance --json
```

## Patterns

### Image-to-Video

Animate single image to video (seedance, veo).

```bash
kie run veo3_fast --prompt "cat waving paw, cinematic" --image ./cat.png --set aspect_ratio=16:9 --wait --timeout 900 --download ./out --json
kie run bytedance/seedance-2 --prompt "drone over valley" --set first_frame_url=./image.png --wait --download ./out --json
```

### Image Edit

Edit image by prompt (nano-banana-edit, flux-kontext).

```bash
kie run google/nano-banana-edit --prompt "replace background with forest, cinematic light" --image ./photo.png --wait --download ./out --json
kie run flux-kontext --prompt "make it anime style" --image ./photo.png --wait --json
```

### Upscale

```bash
kie run topaz/image-upscale --image ./photo.png --wait --download ./out --json
```

### Text-to-Speech

```bash
kie run elevenlabs/text-to-speech-turbo-2-5 --prompt "Привет! Это тест." --wait --download ./out --json
```

### Music (Suno)

```bash
kie run suno --prompt "song about autumn city" --set customMode=true --set style="indie rock, female vocal" --set title="Autumn" --wait --download ./out --json
```

## Cost & Status

```bash
kie cost google/nano-banana --prompt "cat" --json
kie generate list --json        # local history
kie status <taskId> --json
kie wait <taskId> --timeout 900 --json
```

URLs expire ~24h — always use `--wait --download ./out`.
