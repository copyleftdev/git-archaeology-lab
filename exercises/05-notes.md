# Exercise 05 — git notes

**Goal:** attach deployment metadata to a commit without rewriting history.

## Setup

```bash
cd demo-repo
```

## Add a note to a commit

```bash
# note on the v0.2.0 tag commit
git notes add -m "Deployed to staging 2024-11-14T09:12Z | build=ci-882 | PASSED" v0.2.0
```

## Read it back

```bash
git notes show v0.2.0
```

## See notes inline in log

```bash
git log --show-notes --oneline -10
```

The note appears below the commit message, indented under `Notes:`.

## Annotate the bisect culprit

Find the bad commit hash:

```bash
BAD=$(git log --grep "optimize split" --format="%H")
git notes add -m "BUG: split(' ') breaks newlines. Found via bisect 2024-11-15. Fix: split()" "$BAD"
git notes show "$BAD"
```

## Amend an existing note

```bash
git notes append -m "Also breaks tabs." "$BAD"
git notes show "$BAD"
```

## Share notes with a remote

Notes don't push by default:

```bash
# push
git push origin refs/notes/commits

# fetch (on another clone)
git fetch origin refs/notes/commits
git notes show <hash>
```

## The insight

Notes are ideal for CI/CD systems that want to attach build results, deployment timestamps, or test coverage numbers to commits without touching the SHA. The commit hash is stable; the note floats alongside it in a separate ref.
