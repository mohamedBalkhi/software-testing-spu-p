#!/bin/bash
# Installs a pre-commit hook that runs gitleaks before every commit.

set -e
cd "$(git rev-parse --show-toplevel)"

cat > .git/hooks/pre-commit << 'HOOK'
#!/bin/bash
echo "🔍 Running GitLeaks pre-commit scan..."
echo ""

if ! command -v gitleaks &> /dev/null; then
    echo "⚠️  gitleaks not found. Install with: brew install gitleaks"
    exit 1
fi

gitleaks detect --source . --verbose --no-git
STATUS=$?

if [ $STATUS -ne 0 ]; then
    echo ""
    echo "❌ COMMIT BLOCKED — secrets detected!"
    echo "   Fix the issues above before committing."
    exit 1
fi

echo "✅ No secrets found. Proceeding with commit."
HOOK

chmod +x .git/hooks/pre-commit

echo "✅ Pre-commit hook installed."
echo "   GitLeaks will now scan before every commit."
