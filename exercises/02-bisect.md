# Exercise 02 — git bisect

**Goal:** find the exact commit that broke `count_words` for multi-line input — using binary search.

## Setup

```bash
cd demo-repo
```

The test that detects the bug:

```python
# tests/test_counter.py :: test_newlines
assert count_words("hello\nworld") == 2
```

We know `v0.3.0` was clean. HEAD is broken. There are commits in between.

## Manual bisect

```bash
git bisect start
git bisect bad                  # HEAD is broken
git bisect good v0.3.0          # v0.3.0 was fine

# git checks out the midpoint commit
python3 tests/test_counter.py    # PASS or FAIL?

git bisect good   # if tests passed
# — or —
git bisect bad    # if tests failed

# repeat until git prints:
# "<hash> is the first bad commit"

git bisect reset  # back to HEAD
```

## Automated bisect (the real power)

```bash
git bisect start
git bisect bad HEAD
git bisect good v0.3.0
git bisect run python3 tests/test_counter.py
git bisect reset
```

Git drives the binary search itself. With N commits in range it needs ⌈log₂(N)⌉ test runs.

## What you'll find

The culprit commit message is `"perf: optimize split — use explicit delimiter"`.

The change: `text.split()` → `text.split(' ')`. One character. Bisect pinpoints it in three runs instead of you reading 200 commit messages.

## The insight

`git bisect run` accepts any command that exits 0 (good) or non-zero (bad). Your whole test suite, a curl health check, a grep — anything that can detect the regression works as the oracle.
