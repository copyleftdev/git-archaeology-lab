# Exercise 04 — git log -S (the Pickaxe)

**Goal:** find the commit that introduced (and the commit that removed) a hardcoded secret — without reading every diff.

## Setup

```bash
cd demo-repo
```

## Find the literal secret value

```bash
git log -S "xK9-hunter2-prod-8821" --oneline --all
```

One result: the commit that *introduced* the plaintext secret. Even after `fix: remove hardcoded token`, the value lives in git history forever. This is why secrets require rotation, not just deletion.

## Inspect the full diff

```bash
git log -S "xK9-hunter2-prod-8821" -p --all
```

Shows the exact hunk. The `+` line that added the value is right there.

## Broader search — find every commit where METRICS_TOKEN count changed

```bash
git log -S "METRICS_TOKEN" --oneline --all
```

You'll see three commits. Here's why — `-S` counts *occurrences of the string in the file*, not just whether the file was touched:

1. `chore: add metrics token` — added the variable (0 → 1 occurrence in `counter.py`)
2. `fix: remove hardcoded token` — changed `METRICS_TOKEN = "..."` to `METRICS_TOKEN = os.environ.get("METRICS_TOKEN", "")` — now two occurrences on that line (1 → 2)
3. `refactor: extract frequency module` — the line moved to `freq.py` (disappeared from `counter.py`, appeared in `freq.py`)

## Regex variant

`-G` accepts a regex instead of a literal string:

```bash
git log -G "METRICS_TOKEN\s*=" --oneline
```

## The insight

`git log -S` searches diff *content*, not commit messages. It's the correct tool for security audits ("did this secret ever touch our history?"), archaeology ("when was this function signature last changed?"), and blame that crosses file renames.
