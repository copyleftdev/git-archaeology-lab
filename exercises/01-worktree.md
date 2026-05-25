# Exercise 01 — git worktree

**Goal:** run two branches side-by-side without switching or stashing.

## Setup

```bash
cd demo-repo
```

## Steps

### 1. Add a worktree for the bug-fix branch

```bash
git worktree add ../fix-tree fix/split-whitespace
```

You now have:
- `demo-repo/`        → main branch
- `../fix-tree/`      → fix/split-whitespace branch

Both share the same `.git` directory. No second clone needed.

### 2. Verify they're independent

```bash
# in demo-repo — on main (bug present)
python tests/test_counter.py

# in fix-tree — on the fix branch
cd ../fix-tree && python tests/test_counter.py
```

The fix-tree tests pass; the main tests fail. Same repo, zero stashing.

### 3. List all active worktrees

```bash
git worktree list
```

### 4. Clean up

```bash
git worktree remove ../fix-tree
```

## The insight

With AI coding agents (Claude Code, Cursor, Copilot Workspace) you often want one agent working a feature branch while you review another. `git worktree` gives each agent its own directory without a second clone. Disk use is minimal — objects are shared.
