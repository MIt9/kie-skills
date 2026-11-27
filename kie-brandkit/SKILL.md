---
version: 0.1.0
name: kie-brandkit
description: |
  Create and extend visual brand systems via KIE API (kie.ai) and local tooling: palettes, SVG logo marks, typography, mockups, social graphics, packaging, signage, merchandise, posters. Preserves official assets, persists approvals locally. Use when: "create a brand kit", "make visual identity", "design logo and brandbook", "apply logo to assets", "make packaging/signage", or "extend branding". Chain with kie-generate for image production. NOT for unbranded generation (use kie-generate), product photography (use kie-product-photoshoot), or Figma/PSD delivery.
argument-hint: "[brand brief or existing assets] [requested deliverables]"
allowed-tools: Read, Bash
---

# KIE Brandkit (Lite)

Build coherent identity via `kie` CLI + local deterministic tooling. Adapted from `higgsfield-brandkit` — KIE models replace Higgsfield models, same approval flow.

## Bootstrap

1. Resolve `SKILL_ROOT` (the directory containing this `SKILL.md`) and create durable project dir:

   ```bash
   BRANDKIT_WORKDIR="${PWD}/brandkit"
   BRANDKIT_STATE="${BRANDKIT_WORKDIR}/state.json"
   mkdir -p "${BRANDKIT_WORKDIR}"
   ```

2. Read `references/prerequisites.md`. Check tools before stage that needs them. Never install system packages without permission.
3. If `kie` is missing, install it (ask permission):

   ```bash
   npm i -g kie-media-cli   # provides `kie` CLI
   ```

4. If `kie credits` fails with 401, ask user for `KIE_API_KEY` (`kie config --set-key` or `export KIE_API_KEY=...`) and retry.
5. Check model freshness once per day: if `./scripts/sync-models.sh` exists, run it; otherwise if `~/.kie-media/models-cache.json` is missing or not from today, run `kie models --refresh --json >/dev/null`. Use `kie recommend image --json` (and `kie models --search vector --json` for logos) to pick current models, then inspect live contracts:

   ```bash
   kie schema <selected-model> --json
   ```

## CLI mapping (KIE)

| Operation | Higgsfield | KIE |
|---|---|---|
| Discover model | `higgsfield model get <m> --json` | `kie schema <m> --json` / `kie models --search <kw> --json` |
| Generate and poll | `higgsfield generate create <m> ... --wait --json` | `kie run <m> --prompt "..." --wait --download ./out --json` |
| Resume job | `higgsfield generate wait <id> --json` | `kie wait <id> --json` / `kie generate wait <id> --json` |
| Upload asset | `higgsfield upload create <p> --json` | `kie upload <p> --json` (auto-upload also via `--image`/`--set`) |
| Cost estimate | `higgsfield generate cost <m> ...` | `kie cost <m> --prompt "..." --json` / `kie pricing --search <m> --json` |
| State | `python3 "$SKILL_ROOT/scripts/brandkit.py" state ...` | same (local) |
| Preview boards | `python3 "$SKILL_ROOT/scripts/brandkit.py" preview ...` | same |
| Logo inspect/export | `python3 "$SKILL_ROOT/scripts/brandkit.py" logo-...` | same |
| Brandbook build | `python3 "$SKILL_ROOT/scripts/brandkit.py" brandbook-build ...` | same |

Local image paths via `--image` or any `--set` file field are auto-uploaded. Keep deliverables local unless user asks for hosted copy.

## User-facing behavior

- Match user's language. Keep design reasoning, prompts, state mechanics internal.
- At most one short status sentence per generation batch, then quiet until result.
- Ask only unresolved blocking questions, never full questionnaire for partial task.
- After each palette/logo/typography/downstream review, stop and wait for feedback.
- Never infer approval from silence or successful generation.
- Preserve exact user copy. Never invent positioning/values/claims.

## Core workflow

1. **Classify.**
   - `apply-existing`: use supplied official assets without redesign.
   - `extend-partial`: create only missing slots required by output.
   - `create-identity`: create new logo/identity only when explicitly requested.
2. **Read state:**
   ```bash
   python3 "$SKILL_ROOT/scripts/brandkit.py" state --state-file "$BRANDKIT_STATE" --action get_status
   ```
   Never recreate approvals when state file exists.
3. **Intake + asset analysis.** Read `references/intake.md`, `references/asset-analysis.md`, `references/handoff.md`. Lock official logo/palette/typography immediately.
4. **Brand Lock.** Read `references/brand-lock.md`. Record exact spelling, official assets, colors, fonts, layout rules, requested outputs, forbidden treatments.
5. **Require only slots the output uses.**
   - logo-only → palette + logo (new) or official logo alone (existing)
   - palette-only → palette
   - typography-only → typography
   - copy-free mockup/merch → logo; add palette when color needed
   - text-bearing social/packaging/poster/signage → logo + palette + typography
   - Brandbook/deck → logo + palette + typography
6. **Build missing foundation.** Read `references/brandkit-design-brain.md`, `references/concept-boards.md`, then `references/palette.md` / `references/logo.md` / `references/typography.md` as needed.
7. **Continue original request** as soon as required slots approved. Never ask scope again.
8. **Load only requested production module:** `references/mockups.md`, `references/social-templates.md`, `references/packaging.md`, `references/signage.md`, `references/merchandise.md`, `references/presentation-deck.md`, `references/brandbook.md`.
9. **QA and approval.** Read `references/qa-and-iteration.md`. Repair only failing output. Save downstream only after explicit approval with foundation deps.

## KIE generation notes

- Logo/vector: pick a current image/vector model via `kie recommend image --json` or `kie models --search vector --json`, prompt for vector-like output ("flat vector logo, minimal, 2 colors, white background, no text"), and export as SVG/PNG later via local script.
- Cost: before each real `kie run`, use `kie cost <model> --prompt ... --set <same params as run> --json` (price depends on resolution; use `pricing.total` when present) and confirm if >$1 or >10% balance.
- Use `--dry-run` to validate input without spending.
- Pricing: `kie pricing --search <model> --json`.

## References

- `references/prerequisites.md`, `references/intake.md`, `references/asset-analysis.md`, `references/brand-lock.md`, `references/handoff.md`, `references/palette.md`, `references/logo.md`, `references/typography.md`, `references/mockups.md`, `references/social-templates.md`, `references/packaging.md`, `references/signage.md`, `references/merchandise.md`, `references/presentation-deck.md`, `references/brandbook.md`, `references/qa-and-iteration.md` — adapted for KIE.
