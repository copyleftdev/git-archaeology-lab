# Exercise 07 — git sparse-checkout

**Goal:** work in a monorepo and only materialize the packages you actually need.

## Setup

Clone the demo repo into a fresh directory to simulate joining a project:

```bash
cd ..
git clone demo-repo sparse-demo
cd sparse-demo
ls
```

You see everything: `packages/auth/`, `packages/api/`, `packages/ui/`, `src/`, `tests/`. In a real monorepo this is thousands of files you don't care about.

## Enable sparse checkout (cone mode)

```bash
git sparse-checkout init --cone
```

Cone mode works on directory prefixes — fast and simple.

## Tell git which directories you need

Suppose you only work on `packages/api` and `src`:

```bash
git sparse-checkout set packages/api src
ls
```

`packages/auth/` and `packages/ui/` have disappeared from disk. They still exist in git history — `git log` and `git show` still reach them. They're just not on disk.

## Add another directory

```bash
git sparse-checkout add tests
ls tests/
```

## See what's included

```bash
git sparse-checkout list
```

## Restore everything

```bash
git sparse-checkout disable
ls
```

## Lean clone from the start

For huge repos, skip the full clone entirely:

```bash
git clone --filter=blob:none --sparse <url> lean-clone
cd lean-clone
git sparse-checkout set packages/api src
```

`--filter=blob:none` means git only downloads file contents on demand — the history is there, the blobs aren't fetched until you need them.

## The insight

In an AI workflow, sparse checkout reduces the surface area your agent sees. Fewer files means faster greps, leaner context windows, and no accidental edits to packages you don't own. Combine it with a partial clone for the smallest possible footprint.
