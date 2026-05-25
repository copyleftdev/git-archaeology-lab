# Exercise 09 — git blame -C (follow moved code)

**Goal:** see blame attribution survive a file-to-file refactor.

## Setup

```bash
cd demo-repo
```

The history includes a commit `"refactor: extract frequency module to src/freq.py"` that moved `word_frequency` and `top_words` from `src/counter.py` into `src/freq.py`.

## Plain blame — loses origin

```bash
git blame src/freq.py
```

Every line is attributed to the refactor commit. That commit didn't *write* this logic — it just moved it. The real authors are in earlier commits.

## Blame with copy detection

```bash
git blame -C -C -C src/freq.py
```

`-C` flags (you can use up to three):
- First `-C`: detect copies within the same commit
- Second `-C`: detect copies from any commit that touched the file
- Third `-C`: detect copies from *any* commit, even ones that never touched this file

Now the `word_frequency` and `top_words` lines are attributed to `feat: add word_frequency` and `feat: add top_words` — the commits that *created* the logic.

## Side-by-side comparison

```bash
# without copy detection
git blame src/freq.py | head -15

# with copy detection
git blame -C -C -C src/freq.py | head -15
```

## The insight

Refactors obscure authorship in vanilla `git blame`. Any time you move functions between files, copy-detection blame (`-C -C`) gives you the true lineage. It's slower on large files but invaluable for understanding *who decided this logic should work this way* — not just who moved it.
