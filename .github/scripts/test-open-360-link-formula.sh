#!/usr/bin/env bash
set -e

brew update
brew install ffmpeg
brew tap-new --no-git local/open360-ci
cp open-360-link.rb "$(brew --repository local/open360-ci)/Formula/"
brew install --build-from-source local/open360-ci/open-360-link
brew test local/open360-ci/open-360-link
