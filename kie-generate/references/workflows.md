# KIE Workflows (Patterns over Models)

KIE has no server-side workflows like Higgsfield `draw_to_video`/`reframe`. Instead use model patterns. Discover via `kie workflow list` (local) and `kie schema <model>`.

```bash
kie workflow list --json
kie workflow get image-to-video --json
kie recommend video --json
```

## Patterns

### Image-to-Video

Animate single image to video (pick `<video-model>` via `kie recommend video --json`, check `image_field` in `kie schema <video-model> --json`).

```bash
kie run <video-model> --prompt "cat waving paw, cinematic" --image ./cat.png --set aspect_ratio=16:9 --wait --timeout 900 --download ./out --json
kie run <video-model> --prompt "drone over valley" --set first_frame_url=./image.png --wait --download ./out --json
```

### Image Edit

Edit image by prompt (pick `<edit-model>` via `kie models --search edit --json`).

```bash
kie run <edit-model> --prompt "replace background with forest, cinematic light" --image ./photo.png --wait --download ./out --json
```

### Upscale

Pick `<upscale-model>` via `kie models --search upscale --json`:

```bash
kie run <upscale-model> --image ./photo.png --wait --download ./out --json
```

### Text-to-Speech

Pick `<tts-model>` via `kie recommend audio --json` or `kie models --search tts --json`:

```bash
kie run <tts-model> --prompt "Hello! This is a test." --wait --download ./out --json
```

### Music

Pick `<music-model>` via `kie recommend audio --json`:

```bash
kie run <music-model> --prompt "song about autumn city" --set customMode=true --set style="indie rock, female vocal" --set title="Autumn" --wait --download ./out --json
```

## Cost & Status

```bash
kie cost <model> --prompt "cat" --json
kie generate list --json        # local history
kie status <taskId> --json
kie wait <taskId> --timeout 900 --json
```

URLs expire ~24h — always use `--wait --download ./out`.
