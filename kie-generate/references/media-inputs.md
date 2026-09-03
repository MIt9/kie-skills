# KIE Media Inputs

## Path or URL — both work

Every `--image` and any `--set` file field accepts local path **or** remote URL. CLI auto-uploads local files via `https://kieai.redpandaai.co/api/file-stream-upload` and replaces path with returned `downloadUrl`.

```bash
kie run google/nano-banana-edit --prompt "change bg" --image ./photo.png --wait --json
kie run veo3_fast --prompt "animate" --image ./first.png --wait --json
kie run google/nano-banana --prompt "cat" --set image_url=./cat.png --wait --json  # also auto-uploaded
kie run google/nano-banana --prompt "cat" --image https://example.com/cat.png --wait --json
```

Type auto-detected from extension: image (`png`, `jpg`, `webp`), video (`mp4`, `mov`), audio (`mp3`, `wav`).

## Flags

- `--prompt "text"` → mapped to model's `prompt_field` (inspect via `kie schema <model> --json`)
- `--image <path-or-url>` → mapped to `image_field`; repeatable if `image_list=true` (e.g. `image_urls`)
- `--set key=value` → any field; value parsed as JSON (`true`, `42`, `["a"]`) else string; local paths in **any** field auto-uploaded
- `--json-input '{"key":"value"}'` → raw JSON merged on top

For array image fields (e.g. `image_urls`, `reference_image_urls`), either repeat `--image` or pass via `--set`:

```bash
kie run google/nano-banana-edit --prompt "blend" --image ./a.png --image ./b.png --wait
kie run bytedance/seedance-2 --prompt "video" --set first_frame_url=./a.png --wait
```

## Validation

```bash
kie schema google/nano-banana --json | jq .fields
kie schema veo3_fast --json | jq .fields
```

Check `image_field` presence: if `null`, model doesn't accept `--image` — use `--set <field>=<path>` with exact field name from schema.

## Errors

- `Не известно поле изображения, флаг --image не подходит` → use `--set` with schema field name
- `поле X принимает одно изображение, передано: N` → model expects single, not list
- `--image: не файл и не URL: ...` → path doesn't exist or not a file
