# Cost

Credits are KIE's unit, roughly $0.005 each (the live price list is authoritative).

## How the estimate works

`kie cost <model> ...` builds the input exactly as `kie run` would, then looks up the pricing record that matches it. One model usually has several records, one per resolution/quality and per "with video input" / "no video input" variant. The match uses:

- `resolution` (or `quality`) from `--set`
- whether any video input field is set

So **pass the same `--set` params to `kie cost` as to `kie run`**. If you leave `resolution` out, you get the first record in the price list, which can be the most expensive one (e.g. 4K).

## Reading the output (`--json`)

| Field | Meaning |
|---|---|
| `pricing.credits`, `pricing.usd` | price per unit |
| `pricing.unit` | `per second`, `per image`, `per generation`, ... |
| `pricing.total` | only for per-second units with `duration` set: `{credits, usd, seconds}` = full price of the job |
| `pricing.approximate` | matched by description, not exact model id |
| `pricing.description` | which variant was matched (check it says your resolution) |

Charge to confirm = `pricing.total` if present, else `pricing.credits`/`usd` (times the number of images if you generate several).

## Example

```bash
kie cost bytedance/seedance-2 --prompt "..." --set resolution=720p --set duration=5 --json
# 41 credits / per second, total 205 credits (~$1.025), "bytedance/seedance-2, 720p no video input"
kie cost bytedance/seedance-2 --prompt "..." --set resolution=4K --set duration=5 --json
# 208 credits / per second, total 1040 credits (~$5.20)
```

Always check `pricing.description` against what you intend to run. Then compare with `kie credits --json` and ask for confirmation above $1 or 10% of the balance.
