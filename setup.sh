#!/usr/bin/env bash
# git-archaeology-lab setup
# Creates a demo repo with a crafted git history for all 10 exercises.
# Run once. Then cd into demo-repo/ and follow exercises/.
set -euo pipefail

REPO="demo-repo"

if [ -d "$REPO" ]; then
  echo "⚠  $REPO already exists. Remove it first: rm -rf $REPO"
  exit 1
fi

mkdir "$REPO" && cd "$REPO"
git init -q
git config user.email "lab@git-archaeology.dev"
git config user.name "Archaeology Bot"

# ── helpers ──────────────────────────────────────────────────────────────────
commit() { git add -A && git commit -q -m "$1"; }
tag()    { git tag "$1"; }

# ─────────────────────────────────────────────────────────────────────────────
# LAYER 0 — multi-package scaffold  (for sparse-checkout exercise)
# ─────────────────────────────────────────────────────────────────────────────
mkdir -p packages/auth packages/api packages/ui src tests

cat > packages/auth/auth.py << 'EOF'
def verify_token(token: str) -> bool:
    return token.startswith("Bearer ")
EOF

cat > packages/api/routes.py << 'EOF'
ROUTES = ["/health", "/count", "/frequency"]
EOF

cat > packages/ui/app.js << 'EOF'
console.log("word-lab ui");
EOF

cat > src/counter.py << 'EOF'
def count_words(text: str) -> int:
    """Return the number of whitespace-delimited words."""
    return len(text.split())
EOF

cat > tests/test_counter.py << 'EOF'
import sys, os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', 'src'))
from counter import count_words

def test_basic():
    assert count_words("hello world") == 2

def test_newlines():
    # split() handles \n; split(' ') does not — this is the bisect canary
    assert count_words("hello\nworld") == 2

def test_multiple_spaces():
    assert count_words("a   b   c") == 3

if __name__ == "__main__":
    failures = 0
    for name, fn in list(globals().items()):
        if name.startswith("test_"):
            try:
                fn()
                print(f"  PASS  {name}")
            except AssertionError as e:
                print(f"  FAIL  {name}")
                failures += 1
    raise SystemExit(failures)
EOF

commit "init: project skeleton — word counter + multi-package layout"
tag "v0.1.0"

# ─────────────────────────────────────────────────────────────────────────────
# LAYER 1 — grow the feature set
# ─────────────────────────────────────────────────────────────────────────────
cat >> src/counter.py << 'EOF'

def word_frequency(text: str) -> dict:
    """Return {word: count} for every lowercase token."""
    freq: dict = {}
    for word in text.lower().split():
        freq[word] = freq.get(word, 0) + 1
    return freq
EOF
commit "feat: add word_frequency"

cat >> src/counter.py << 'EOF'

def top_words(text: str, n: int = 5) -> list:
    """Return the n most-frequent words as [(word, count)] pairs."""
    freq = word_frequency(text)
    return sorted(freq.items(), key=lambda x: x[1], reverse=True)[:n]
EOF
commit "feat: add top_words"

# ─────────────────────────────────────────────────────────────────────────────
# LAYER 2 — secret committed, then removed  (for pickaxe exercise)
# ─────────────────────────────────────────────────────────────────────────────
cat >> src/counter.py << 'EOF'

# TODO: move to env before release
METRICS_TOKEN = "xK9-hunter2-prod-8821"
EOF
commit "chore: add metrics token (temp)"

cat > src/counter.py << 'EOF'
import os

def count_words(text: str) -> int:
    """Return the number of whitespace-delimited words."""
    return len(text.split())

def word_frequency(text: str) -> dict:
    freq: dict = {}
    for word in text.lower().split():
        freq[word] = freq.get(word, 0) + 1
    return freq

def top_words(text: str, n: int = 5) -> list:
    freq = word_frequency(text)
    return sorted(freq.items(), key=lambda x: x[1], reverse=True)[:n]

METRICS_TOKEN = os.environ.get("METRICS_TOKEN", "")
EOF
commit "fix: remove hardcoded token, use env var"

tag "v0.2.0"

# ─────────────────────────────────────────────────────────────────────────────
# LAYER 3 — more features before the bug
# ─────────────────────────────────────────────────────────────────────────────
cat >> src/counter.py << 'EOF'

def sentence_count(text: str) -> int:
    """Count sentences by terminal punctuation."""
    return sum(1 for ch in text if ch in ".!?")
EOF
commit "feat: add sentence_count"

cat >> src/counter.py << 'EOF'

def strip_punctuation(text: str) -> str:
    """Remove common punctuation so word counts aren't skewed."""
    import string
    return text.translate(str.maketrans("", "", string.punctuation))
EOF
commit "feat: add strip_punctuation"

tag "v0.3.0"  # last known-good tag before the bug

# ─────────────────────────────────────────────────────────────────────────────
# LAYER 4 — code moved to freq.py  (for git blame -C exercise)
# ─────────────────────────────────────────────────────────────────────────────
cat > src/freq.py << 'EOF'
"""Frequency analysis helpers, extracted from counter.py."""
import os

METRICS_TOKEN = os.environ.get("METRICS_TOKEN", "")

def word_frequency(text: str) -> dict:
    freq: dict = {}
    for word in text.lower().split():
        freq[word] = freq.get(word, 0) + 1
    return freq

def top_words(text: str, n: int = 5) -> list:
    freq = word_frequency(text)
    return sorted(freq.items(), key=lambda x: x[1], reverse=True)[:n]
EOF

cat > src/counter.py << 'EOF'
import os, string
from freq import word_frequency, top_words

def count_words(text: str) -> int:
    return len(text.split())

def sentence_count(text: str) -> int:
    return sum(1 for ch in text if ch in ".!?")

def strip_punctuation(text: str) -> str:
    return text.translate(str.maketrans("", "", string.punctuation))
EOF
commit "refactor: extract frequency module to src/freq.py"

# ─────────────────────────────────────────────────────────────────────────────
# LAYER 5 — THE BUG  (for git bisect exercise)
# split(' ') breaks on \n and multiple spaces
# ─────────────────────────────────────────────────────────────────────────────
cat > src/counter.py << 'EOF'
import os, string
from freq import word_frequency, top_words

def count_words(text: str) -> int:
    # BUG: split(' ') does not handle newlines or runs of whitespace
    return len(text.split(' '))

def sentence_count(text: str) -> int:
    return sum(1 for ch in text if ch in ".!?")

def strip_punctuation(text: str) -> str:
    return text.translate(str.maketrans("", "", string.punctuation))
EOF
commit "perf: optimize split — use explicit delimiter"

# two more commits after the bug so bisect has work to do
cat >> src/freq.py << 'EOF'

def char_frequency(text: str) -> dict:
    """Character-level frequency map."""
    freq: dict = {}
    for ch in text:
        freq[ch] = freq.get(ch, 0) + 1
    return freq
EOF
commit "feat: add char_frequency"

cat > packages/api/routes.py << 'EOF'
ROUTES = ["/health", "/count", "/frequency", "/top", "/chars"]
EOF
commit "chore: register new api routes"

# ─────────────────────────────────────────────────────────────────────────────
# LAYER 6 — rerere branches  (conflict setup for rerere exercise)
# ─────────────────────────────────────────────────────────────────────────────
# branch A: makes count_words case-normalising
git checkout -q -b feature/lowercase-count
cat > src/counter.py << 'EOF'
import os, string
from freq import word_frequency, top_words

def count_words(text: str) -> int:
    return len(text.lower().split(' '))

def sentence_count(text: str) -> int:
    return sum(1 for ch in text if ch in ".!?")

def strip_punctuation(text: str) -> str:
    return text.translate(str.maketrans("", "", string.punctuation))
EOF
commit "feat: lowercase before counting"

git checkout -q main

# branch B: fixes the split bug on main (deliberate conflict)
git checkout -q -b fix/split-whitespace
cat > src/counter.py << 'EOF'
import os, string
from freq import word_frequency, top_words

def count_words(text: str) -> int:
    return len(text.split())

def sentence_count(text: str) -> int:
    return sum(1 for ch in text if ch in ".!?")

def strip_punctuation(text: str) -> str:
    return text.translate(str.maketrans("", "", string.punctuation))
EOF
commit "fix: revert split to handle all whitespace"

git checkout -q main

# ─────────────────────────────────────────────────────────────────────────────
# LAYER 7 — range-diff branches  (two polish sequences)
# ─────────────────────────────────────────────────────────────────────────────
git checkout -q -b polish/v1 v0.3.0
echo "# word-lab" > README.md
commit "docs: add readme stub"
echo "word-lab v0.3" >> README.md
commit "docs: add version line"
echo "MIT License" > LICENSE
commit "chore: add license"

git checkout -q -b polish/v2 v0.3.0
echo "# word-lab — text analysis tools" > README.md
commit "docs: add readme with description"
echo "word-lab v0.3.0" >> README.md
commit "docs: add semver version"
echo "MIT License 2024" > LICENSE
commit "chore: add license with year"

git checkout -q main

# ─────────────────────────────────────────────────────────────────────────────
# done
# ─────────────────────────────────────────────────────────────────────────────
echo ""
echo "✓  demo-repo created with $(git log --oneline | wc -l | tr -d ' ') commits"
echo ""
echo "Branches:"
git branch -a
echo ""
echo "Tags:"
git tag
echo ""
echo "Next: cd demo-repo && open ../exercises/01-worktree.md"
