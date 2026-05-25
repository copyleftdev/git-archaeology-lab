# Exercise 03 — git rerere

**Goal:** resolve a merge conflict once, then have git re-apply that resolution automatically.

## Setup

```bash
cd demo-repo
git config rerere.enabled true
```

## The conflict scenario

Both `fix/split-whitespace` and `feature/lowercase-count` modified `src/counter.py`'s `count_words` function in incompatible ways. Merging either branch into main produces a conflict.

## Step 1 — trigger the conflict and resolve it

```bash
git checkout main
git merge fix/split-whitespace
```

You'll see a conflict in `src/counter.py`. Resolve it manually — pick the corrected `text.split()` version:

```python
def count_words(text: str) -> int:
    return len(text.split())
```

```bash
git add src/counter.py
git commit -m "merge: fix/split-whitespace with rerere resolution"
```

Rerere silently recorded your resolution fingerprint.

## Step 2 — reset and replay

```bash
git reset --hard HEAD~1          # undo the merge
git merge feature/lowercase-count
```

Same conflict zone. Different branch. Watch what happens:

```bash
git status
# rerere: re-applying resolution...
```

Rerere detects the matching conflict pattern and applies your saved fix. You just confirm:

```bash
git add src/counter.py
git commit -m "merge: feature/lowercase-count — rerere auto-resolved"
```

## Where rerere stores resolutions

```bash
ls .git/rr-cache/
```

Each subdirectory is a content-addressed conflict fingerprint → resolution pair.

## The insight

Interactive rebases where the same conflict appears across 10 commits are where rerere saves the most time. Enable it globally once:

```bash
git config --global rerere.enabled true
```

and forget it's there — until you notice conflicts silently resolving themselves.
