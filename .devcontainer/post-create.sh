#!/usr/bin/env bash
# Runs once when the Codespace is created: installs OpenCode and dtctl, sets up a read-only
# Playground context and installs the demo skill from this checkout.

# Not -e: one failed step should not hide the others. Each step reports its own status.
set -uo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="$HOME/.local/bin"
PLAYGROUND="https://playground.apps.dynatrace.com"
mkdir -p "$BIN_DIR"
export PATH="$BIN_DIR:$PATH"

STATUS_OPENCODE="not installed"
STATUS_DTCTL="not installed"
STATUS_CONTEXT="not set"
STATUS_SKILL="not installed"

echo "[1/4] Installing OpenCode..."
if npm install -g opencode-ai >/tmp/opencode-install.log 2>&1 && command -v opencode >/dev/null; then
  mkdir -p "$HOME/.config/opencode"
  # A free bundled model, so the demo runs without an API key. /connect switches to your own provider.
  cat > "$HOME/.config/opencode/opencode.json" <<'EOF'
{
  "$schema": "https://opencode.ai/config.json",
  "model": "opencode/nemotron-3-ultra-free"
}
EOF
  STATUS_OPENCODE="OK ($(opencode --version 2>/dev/null | head -1))"
else
  STATUS_OPENCODE="FAILED, see /tmp/opencode-install.log"
fi
echo "      $STATUS_OPENCODE"

echo "[2/4] Installing dtctl..."
# The version comes from the /releases/latest redirect, not api.github.com: the unauthenticated API is
# rate-limited per IP, and Codespaces share egress IPs.
if TAG_URL=$(curl -fsSL --retry 3 -o /dev/null -w '%{url_effective}' \
    https://github.com/dynatrace-oss/dtctl/releases/latest 2>/tmp/dtctl-install.log) \
    && [[ "$TAG_URL" == */releases/tag/v* ]]; then
  VERSION="${TAG_URL##*/releases/tag/v}"
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64) ARCH=amd64 ;;
    aarch64 | arm64) ARCH=arm64 ;;
  esac
  TMP="$(mktemp -d)"
  if curl -fsSL --retry 3 \
      "https://github.com/dynatrace-oss/dtctl/releases/download/v${VERSION}/dtctl_${VERSION}_linux_${ARCH}.tar.gz" \
      -o "$TMP/dtctl.tar.gz" 2>>/tmp/dtctl-install.log \
      && tar -xzf "$TMP/dtctl.tar.gz" -C "$TMP" \
      && install -m 0755 "$TMP/dtctl" "$BIN_DIR/dtctl"; then
    STATUS_DTCTL="OK ($(dtctl version 2>/dev/null | head -1))"
  else
    STATUS_DTCTL="FAILED, download or extract failed, see /tmp/dtctl-install.log"
  fi
  rm -rf "$TMP"
else
  STATUS_DTCTL="FAILED, could not resolve the latest release, see /tmp/dtctl-install.log"
fi
for profile in "$HOME/.bashrc" "$HOME/.profile"; do
  grep -qF '/.local/bin' "$profile" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$profile"
done
echo "      $STATUS_DTCTL"

echo "[3/4] Setting up the read-only Playground context..."
if command -v dtctl >/dev/null \
    && dtctl config set-context playground --environment "$PLAYGROUND" --safety-level readonly >/dev/null 2>&1 \
    && dtctl config use-context playground >/dev/null 2>&1; then
  STATUS_CONTEXT="OK (playground, readonly, current)"
else
  STATUS_CONTEXT="FAILED, needs dtctl"
fi
echo "      $STATUS_CONTEXT"

echo "[4/4] Installing the demo skill..."
SKILL_SRC="$REPO_DIR/skills/running-dynatrace-demos"
STATUS_SKILL="OK"
# OpenCode reads the first two; Claude Code reads ~/.claude/skills, for anyone who installs it by hand.
for dir in "$HOME/.config/opencode/skills" "$HOME/.agents/skills" "$HOME/.claude/skills"; do
  mkdir -p "$dir" && rm -rf "$dir/running-dynatrace-demos" && cp -r "$SKILL_SRC" "$dir/" \
    || STATUS_SKILL="FAILED for $dir"
done
echo "      $STATUS_SKILL"

cat <<EOF

================================================================
  OpenCode    : $STATUS_OPENCODE
  dtctl       : $STATUS_DTCTL
  Context     : $STATUS_CONTEXT
  Demo skill  : $STATUS_SKILL
================================================================

  One step is left: sign in to the Dynatrace Playground.

    dtctl auth login --context playground --environment $PLAYGROUND

  If the browser ends on a "can't connect" page, copy that page's URL
  into the prompt in the terminal.

  Then start OpenCode and ask for a demo:

    opencode
    > Run a Dynatrace demo for me.

================================================================
EOF
