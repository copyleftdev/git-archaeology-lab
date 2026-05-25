# Exercise 08 — git commit --fixup + git rebase --autosquash

**Goal:** correct a past commit cleanly without a painful interactive rebase.

## Setup

```bash
cd demo-repo
git checkout -b exercise/fixup-demo
```

## Create a small commit sequence with a mistake in it

```bash
echo "# word-lab" > README.md
git add README.md && git commit -m "docs: add README"

echo "Fast text analysis tools for Python." >> README.md
git add README.md && git commit -m "docs: add project description"

echo "## Instalation" >> README.md   # <-- typo: Instalation
git add README.md && git commit -m "docs: add install header"

echo "" >> README.md
echo "pip install word-lab" >> README.md
git add README.md && git commit -m "docs: add install command"
```

You now have 4 commits. The third one has a typo (`Instalation`).

```bash
git log --oneline -4
```

## Fix the typo and target the right commit

```bash
# find the hash of the typo commit
TYPO=$(git log --grep "install header" --format="%H")

# fix the file
sed -i 's/Instalation/Installation/' README.md

# stage it as a fixup for that specific commit
git add README.md
git commit --fixup "$TYPO"
```

Git creates a commit named `fixup! docs: add install header`.

```bash
git log --oneline -5
```

## Let autosquash reorder and squash

```bash
git rebase -i --autosquash HEAD~5
```

Git opens the rebase todo list with the fixup already placed directly below its target and marked `fixup`. Just save and close — no editing needed.

```bash
git log --oneline -4
# the fixup commit is gone; the typo commit now has the corrected content
```

## Global config (so you never have to type --autosquash)

```bash
git config --global rebase.autoSquash true
```

After this, `git rebase -i` always applies `--autosquash` behaviour automatically.

## The insight

`--fixup` is the honest alternative to `git commit --amend`. Amend rewrites HEAD; fixup targets any prior commit and leaves an auditable trail until the rebase squashes it. CI pipelines can see the fixup commit; `git log` stays clean after.
