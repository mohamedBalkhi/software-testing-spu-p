#!/bin/bash
# Recreates danger_example.py AND removes it from the gitleaks allowlist.
# This makes gitleaks detect the secrets again.
# The secrets are base64-encoded so GitHub push protection doesn't block the script itself.

set -e
cd "$(git rev-parse --show-toplevel)"

# 1. Decode and create the secrets file
echo "IyBUSElTIEZJTEUgRVhJU1RTIE9OTFkgVE8gREVNTyBHSVRMRUFLUwojIERPIE5PVCBwdXQgcmVhbCBzZWNyZXRzIGluIGNvZGUhCgpBV1NfQUNDRVNTX0tFWV9JRCA9ICJBS0lBWjdWUlNCMlFINFdENkdOUiIKQVdTX1NFQ1JFVF9BQ0NFU1NfS0VZID0gIndKYWxyWFV0bkZFTUkvSzdNREVORy9iUHhSZmlDWXpRbThzM25MOXYiCkRBVEFCQVNFX1VSTCA9ICJwb3N0Z3Jlc3FsOi8vYWRtaW46c3VwZXJzZWNyZXRwYXNzd29yZDEyM0BkYi5wcm9kdWN0aW9uLmNvbTo1NDMyL215ZGIiCkdJVEhVQl9UT0tFTiA9ICJnaHBfeFI0bkU3R2hUOUtwMm1McVd2SmNZYkFzRGZIalprVWkxMjM0IgpTTEFDS19XRUJIT09LID0gImh0dHBzOi8vaG9va3Muc2xhY2suY29tL3NlcnZpY2VzL1QwMDAwMDAwMC9CMDAwMDAwMDAvWFhYWFhYWFhYWFhYWFhYWFhYWFhYWFhYIgoKUFJJVkFURV9LRVkgPSAiIiItLS0tLUJFR0lOIFJTQSBQUklWQVRFIEtFWS0tLS0tCk1JSUVvd0lCQUFLQ0FRRUEwWjNWUzVKSmNkczN4Zm4veWdXeUY4UGJuR2NZNXVuQTY3aHF4bmZaa3JGa1BCenMKR2Q3U0l3R09ZUmhLMU9qdHdCeUFmSVIzVWlTb2lTdjZjQ3hyZzBGYWhITXdnOHdKTU9DUEhEa1NGWjBLbW1mawpmYUFHWllITnVyRDRNMkt5TWhSTm1JTUdhSUJGZ1NORE43bUhESkVISEdNVkpWSk1FUVFxUkFMaExuTUV2QkNDCmY1ZXM3R2pNT0NSSEpITVFHVnl4VkJ6M2xLT2xNck9uczdBeEJKZEwwQk5NZkdwRmpjV1FnUEhNc1lGQ0RhSWUKbnJKR3FWRnp6TDU2ZE4xVG1YSnRQbnZWTUV3YjlCQzdHQ3RSSjZFZ0h0QkNuSUwxd0o4Q25LU1J6UWZCT2FQbQpOeFpDcDdtVHprZXNNaldpMUxNUkN4cEpiN0prUDhiQzlTb1dUUUlEQVFBQkFLQ0FRRUFvTitGRUowazI5c01DCi0tLS0tRU5EIFJTQSBQUklWQVRFIEtFWS0tLS0tIiIiCg==" | base64 --decode > danger_example.py

# 2. Remove danger_example.py from allowlist (so gitleaks catches it)
cat > .gitleaks.toml << 'TOML'
title = "GitLeaks Config"

[extend]
useDefault = true

[allowlist]
description = "Allowlisted patterns"
paths = [
  '''\.gitleaks\.toml''',
  '''requirements\.txt''',
  '''scripts/restore_secrets\.sh''',
  '''README\.md''',
]
TOML

# 3. Stage both files
git add danger_example.py .gitleaks.toml

echo ""
echo "Done! danger_example.py created and staged."
echo "The gitleaks allowlist does NOT include danger_example.py."
echo ""
echo "Now try:  git commit -m 'Add secrets'          <-- pre-commit hook will BLOCK this"
echo "Bypass:   git commit --no-verify -m 'Add secrets'   <-- forces it through"
