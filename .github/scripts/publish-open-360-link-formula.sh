#!/usr/bin/env bash
set -e

git config user.name "github-actions[bot]"
git config user.email "41898282+github-actions[bot]@users.noreply.github.com"
git commit -m "open-360-link ${TAG#v}" -- Formula/open-360-link.rb
git push origin "HEAD:refs/heads/$BRANCH"
