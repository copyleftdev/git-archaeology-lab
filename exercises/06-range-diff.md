# Exercise 06 — git range-diff

**Goal:** verify that two parallel commit sequences cover the same ground — patch by patch.

## Setup

```bash
cd demo-repo
```

The repo has two branches that both polished the project from `v0.3.0` with three commits each:

- `polish/v1` — minimal edits
- `polish/v2` — slightly more descriptive versions of the same edits

## Compare them

```bash
git range-diff v0.3.0..polish/v1 v0.3.0..polish/v2
```

Output format for each commit pair:

```
1:  <sha1>  =  1:  <sha2>  docs: add readme stub
2:  <sha1>  =  2:  <sha2>  docs: add version line
3:  <sha1>  =  3:  <sha2>  chore: add license
```

`=` means the patches are equivalent. A `!` means the patches differ — and git shows you the diff-of-diffs inline.

## Introduce a deliberate difference

```bash
git checkout polish/v2
echo "extra line" >> README.md
git commit --amend --no-edit
git checkout main
```

Now re-run the range-diff:

```bash
git range-diff v0.3.0..polish/v1 v0.3.0..polish/v2
```

Commit 1 now shows `!` and the extra line appears highlighted in the inner diff.

```bash
# reset the amend
git checkout polish/v2
git reset --hard HEAD~1
git cherry-pick polish/v2@{1}  # re-apply original
git checkout main
```

## The rebase use case

After rebasing a long branch, `range-diff` verifies nothing drifted:

```bash
git range-diff main@{1} main feature-branch
```

Every `=` means the rebase was clean. Any `!` means a patch changed — investigate before merging.

## The insight

`git range-diff` is the answer to "I rebased 20 commits — did any of them change?" Code review tools don't show you this. Only `range-diff` does.
