# Exercise 10 — git bundle

**Goal:** pack the entire repo into a single portable file and restore it on the other side.

## Setup

```bash
cd demo-repo
```

## Bundle the full repo

```bash
git bundle create ../word-lab.bundle --all
ls -lh ../word-lab.bundle
```

The `.bundle` file contains every ref, every object, every branch and tag. It's a valid git remote.

## Verify the bundle is self-contained

```bash
git bundle verify ../word-lab.bundle
```

Git checks that the bundle has everything needed to reconstruct history from scratch.

## Clone from the bundle

```bash
cd ..
git clone word-lab.bundle restored-repo
cd restored-repo
git log --oneline -5
git branch -a
```

Full history, all branches and tags — from a file.

## Bundle only a delta (efficient sync)

```bash
cd demo-repo
# bundle only what's ahead of v0.2.0
git bundle create ../delta.bundle main ^v0.2.0
ls -lh ../delta.bundle
```

Significantly smaller. Useful when you've already synced `v0.2.0` to the other machine and only need the new commits.

## Apply a delta bundle

```bash
cd ../restored-repo
git fetch ../delta.bundle main:main
git log --oneline -5
```

## The real scenarios

| Scenario | Command |
|---|---|
| Full offline backup | `git bundle create backup.bundle --all` |
| Sync to air-gapped machine | `git bundle create delta.bundle main ^last-synced-tag` |
| Send a PR via email/USB | `git bundle create pr.bundle feature-branch ^main` |
| Restore | `git clone repo.bundle local/` or `git fetch repo.bundle ref:ref` |

## The insight

A bundle is a git remote that fits on a USB drive. No server, no network, no GitHub account required. It's the correct tool when the network is unavailable, untrusted, or nonexistent.
