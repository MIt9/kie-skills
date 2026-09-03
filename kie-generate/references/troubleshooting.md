# KIE Troubleshooting

## Error codes (from `src/client.js:42`)

- `401` — invalid API key. Fix: `kie config --set-key <key>` or `export KIE_API_KEY=...`, then `kie credits`.
- `402` — out of credits. Fix: top up at https://kie.ai, check `kie credits`.
- `422` — validation (missing/invalid fields). Fix: `kie schema <model> --json` → check `required`, `enum`, `default`. Use `--dry-run` before real run. Check `image_field` if `--image` rejected.
- `429` — rate limit. Fix: wait and retry.
- `451` — input image not fetchable. Fix: re-upload local file, or use `kie upload ./file` → URL.
- `455` — maintenance. Retry later.
- `501` — generation failed. Check fail_msg, try different params/model.

## Common issues

### Unknown model

```
Неизвестная модель: "foo"
```
Fix: `kie models --search foo --json` or `kie models --refresh --json`. For outside registry, add `--api jobs|veo|...`.

### Missing required fields

```
Не заполнены обязательные поля:
  - prompt (через --prompt)
```
Fix: add `--prompt` or `--set field=value`. See `kie schema <model> --json`.

### Image flag rejected

```
Для модели X не известно поле изображения, флаг --image не подходит
```
Fix: `kie schema X --json` → find image field name (`first_frame_url`, `image_url`, etc.) → `--set field=./file`.

### Stale model

Model marked `[stale]` in `kie models --json` → removed from live catalog. Find fresh alternative via `kie models --search <keyword> --json` and `kie recommend`.

### Dry-run vs real

Always validate with `--dry-run` before spending credits:

```bash
kie run google/nano-banana --prompt "cat" --dry-run --json
kie cost google/nano-banana --prompt "cat" --json
```

### Schema cache

Live schema cached 24h at `~/.velsvisual/schema-cache.json`. Force refresh: `kie run ... --refresh-schema` or `kie schema <model> --refresh`.

### History

Local history at `~/.velsvisual/history.json`. List: `kie generate list --json`.
