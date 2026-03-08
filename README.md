# Testing Demo — Software Testing Practical 02

A minimal Python project demonstrating **pytest**, **GitHub Actions CI/CD**, and **GitLeaks** secret scanning.

## Quick Start

```bash
# 1. Create and activate a virtual environment (recommended)
python3 -m venv venv
source venv/bin/activate

# 2. Install dependencies
pip install -r requirements.txt

# 3. Run tests
pytest -v
```

## Key Commands

| Command | What it does |
|---------|-------------|
| `pip install -r requirements.txt` | Install pytest |
| `pytest -v` | Run all tests with verbose output |
| `gitleaks detect --source . --verbose` | Scan repo for leaked secrets |

> **Note:** Install gitleaks separately: `brew install gitleaks`

## GitHub Actions Pipeline

The CI pipeline (`.github/workflows/ci.yml`) runs **3 jobs**:

1. **test** — Sets up Python 3.12, installs deps, runs `pytest -v`
2. **security** — Runs GitLeaks to scan for hardcoded secrets
3. **placeholder-deploy** — Runs only after both `test` and `security` pass; prints a fake deploy message

The pipeline triggers on:
- Push to `main` or `development` branches
- Pull requests targeting `main`
- Tag creation matching `v*` (e.g., `v1.0.0`)

## Demo: pytest

```bash
pytest -v
```

Expected output:
```
tests/test_calculator.py::test_add PASSED                                [ 16%]
tests/test_calculator.py::test_add_negative PASSED                       [ 33%]
tests/test_calculator.py::test_subtract PASSED                           [ 50%]
tests/test_calculator.py::test_multiply PASSED                           [ 66%]
tests/test_calculator.py::test_divide PASSED                             [ 83%]
tests/test_calculator.py::test_divide_by_zero PASSED                     [100%]

============================== 6 passed in 0.02s ===============================
```

### Demo: Failing Test

Open `tests/test_calculator.py` and uncomment `test_add_broken`, then run `pytest -v` again.

Expected output:
```
tests/test_calculator.py::test_add PASSED                                [ 14%]
tests/test_calculator.py::test_add_negative PASSED                       [ 28%]
tests/test_calculator.py::test_subtract PASSED                           [ 42%]
tests/test_calculator.py::test_multiply PASSED                           [ 57%]
tests/test_calculator.py::test_divide PASSED                             [ 71%]
tests/test_calculator.py::test_divide_by_zero PASSED                     [ 85%]
tests/test_calculator.py::test_add_broken FAILED                         [100%]

FAILED tests/test_calculator.py::test_add_broken - assert 4 == 5

============================== 1 failed, 6 passed in 0.03s ====================
```

## Demo: GitLeaks (Full Flow)

This demo shows gitleaks catching secrets at **three levels**: pre-commit hook, CI pipeline, and resolution.

### Setup (before the demo)
ON MACOS
```bash
brew install gitleaks              # if not already installed
./scripts/setup_hooks.sh           # install the pre-commit hook
```

### Step 1 — Pre-commit hook blocks the commit

```bash
./scripts/restore_secrets.sh
```

Expected output:
```
Done! danger_example.py created and staged.

Now try:  git commit -m 'Add secrets'   ← the pre-commit hook will BLOCK this!
Bypass:  git commit --no-verify -m 'Add secrets'   ← forces the commit through
```

Now try to commit:
```bash
git commit -m "Add secrets"
```

Expected output (commit is **blocked**):
```
🔍 Running GitLeaks pre-commit scan...

Finding:     ...some_key = "some value"
RuleID:      aws-access-token
...etc
leaks found: 5

❌ COMMIT BLOCKED — secrets detected!
   Fix the issues above before committing.
```

### Step 2 — Bypass the hook, push, CI pipeline fails

```bash
git commit --no-verify -m "Add secrets"
```

Expected output (commit goes through):
```
[main xxxxxxx] Add secrets
 1 file changed, 17 insertions(+)
 create mode 100644 danger_example.py
```

Now push to remote:
```bash
git push
```

Go to the **Actions** tab on GitHub — the `security` job will **fail** because gitleaks catches the secrets in the pipeline too. The `placeholder-deploy` job will be **skipped** since it depends on `security` passing.

### Step 3 — Remove secrets, everything passes

```bash
./scripts/remove_secrets.sh
```

Expected output:
```
Step 1: Removing danger_example.py from working tree and entire git history...
Rewrite xxxxxxx (1/1)
Ref 'refs/heads/main' was rewritten

Step 2: Verifying with gitleaks...
no leaks found

Done! danger_example.py is gone from all commits.
Now push with:  git push --force-with-lease
```

Now push the cleaned history:
```bash
git push --force-with-lease
```

Go back to the **Actions** tab — the pipeline will now **pass** all 3 jobs: test, security, and deploy.

### Helper Scripts

| Script | Purpose |
|--------|---------|
| `./scripts/setup_hooks.sh` | Installs the gitleaks pre-commit hook |
| `./scripts/restore_secrets.sh` | Recreates `danger_example.py` and stages it |
| `./scripts/remove_secrets.sh` | Removes `danger_example.py` from tree and full git history |
