#!/bin/sh
# Shadow one-command installer for this private repository.
# Needs the GitHub CLI, logged in with an account that was invited here:
#   gh api -H "Accept: application/vnd.github.raw" repos/raiharsh88/shadow-releases/contents/get.sh | sh
# It downloads the newest release bundle, checks its SHA-256 and runs the
# installer inside it (shadow goes to ~/.local/bin; nothing else is changed).
set -eu
REPO=raiharsh88/shadow-releases
say() { printf '%s\n' "$*" >&2; }
command -v gh >/dev/null 2>&1 || { say "shadow: the GitHub CLI is needed: brew install gh, then: gh auth login"; exit 1; }
gh auth status >/dev/null 2>&1 || { say "shadow: not logged in to GitHub: run gh auth login, then this command again"; exit 1; }
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT INT TERM
say "shadow: downloading the newest bundle from $REPO"
gh release download --repo "$REPO" --pattern '*-macos.tar.gz' --pattern '*-macos.tar.gz.sha256' --dir "$T" --clobber \
  || { say "shadow: download failed (were you invited to $REPO, and did you accept?)"; exit 1; }
( cd "$T" && shasum -a 256 -c ./*-macos.tar.gz.sha256 >/dev/null 2>&1 ) || { say "shadow: the bundle does not match its SHA-256; not installing"; exit 1; }
tar -xzf "$T"/*-macos.tar.gz -C "$T"
sh "$T"/shadow-*-macos/install.sh
