#!/usr/bin/env bash
set -e

tag=$(gh api repos/lucasoskorep/open-360-link/releases/latest --jq .tag_name)
python3 .github/scripts/update-open-360-link.py "$tag" >> "$GITHUB_OUTPUT"
