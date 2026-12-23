#!/bin/sh
# rattle-plantuml installer: downloads the static x86-64 Linux binary
# from GitHub Releases, verifies its SHA-256 checksum, and installs
# it as `rattle-plantuml`.
#
#   curl -fsSL https://raw.githubusercontent.com/JehadurRE/rattle-plantuml/main/install.sh | sh
#
# Environment:
#   INSTALL_DIR              install directory (default: $HOME/.local/bin)
#   RATTLE_PLANTUML_VERSION   pin a release tag (e.g. v0.1.0 or 0.1.0;
#                            default: latest release)
#   RATTLE_PLANTUML_BASE_URL  release download base URL override
#                            (mirrors / offline testing)
set -eu

REPO="JehadurRE/rattle-plantuml"
INSTALL_DIR="${INSTALL_DIR:-$HOME/.local/bin}"

fail() {
    echo "install.sh: error: $*" >&2
    exit 1
}

command -v curl >/dev/null 2>&1 || fail "curl is required"

os="$(uname -s)"
arch="$(uname -m)"
if [ "$os" != "Linux" ] || { [ "$arch" != "x86_64" ] && [ "$arch" != "amd64" ]; }; then
    fail "prebuilt binaries are Linux x86-64 only (got $os/$arch); build from source (see README) or use a locally built Docker image: docker run --rm -i rattle-plantuml -pipe < diagram.puml > diagram.svg"
fi

if command -v sha256sum >/dev/null 2>&1; then
    sha256_check() { sha256sum -c -; }
elif command -v shasum >/dev/null 2>&1; then
    sha256_check() { shasum -a 256 -c -; }
else
    fail "sha256sum or shasum is required to verify the download"
fi

version="${RATTLE_PLANTUML_VERSION:-}"
if [ -n "$version" ]; then
    case "$version" in
        v*) ;;
        *) version="v$version" ;;
    esac
else
    # Resolve the latest release tag from the redirect target, no API.
    latest_url="$(curl -fsSL -o /dev/null -w '%{url_effective}' \
        "https://github.com/$REPO/releases/latest")" \
        || fail "could not resolve the latest release"
    version="${latest_url##*/}"
    case "$version" in
        v*) ;;
        *) fail "unexpected latest-release URL: $latest_url" ;;
    esac
fi

asset="rattle-plantuml-$version-x86_64-linux"
base="${RATTLE_PLANTUML_BASE_URL:-https://github.com/$REPO/releases/download/$version}"

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT INT TERM

echo "install.sh: downloading rattle-plantuml $version"
curl -fsSL -o "$tmp/$asset" "$base/$asset" \
    || fail "download failed: $base/$asset"
curl -fsSL -o "$tmp/SHA256SUMS.txt" "$base/SHA256SUMS.txt" \
    || fail "download failed: $base/SHA256SUMS.txt"

# Verify: the checksum line for our asset must exist and match.
line="$(grep " $asset\$" "$tmp/SHA256SUMS.txt" || true)"
[ -n "$line" ] || fail "SHA256SUMS.txt has no entry for $asset"
if ! (cd "$tmp" && printf '%s\n' "$line" | sha256_check >/dev/null); then
    fail "SHA-256 checksum mismatch for $asset; refusing to install"
fi
echo "install.sh: checksum verified"

mkdir -p "$INSTALL_DIR"
cp "$tmp/$asset" "$INSTALL_DIR/rattle-plantuml"
chmod 0755 "$INSTALL_DIR/rattle-plantuml"

"$INSTALL_DIR/rattle-plantuml" --version \
    || fail "installed binary does not run: $INSTALL_DIR/rattle-plantuml"
echo "install.sh: installed $INSTALL_DIR/rattle-plantuml"

case ":$PATH:" in
    *":$INSTALL_DIR:"*) ;;
    *) echo "install.sh: note: $INSTALL_DIR is not on your PATH" ;;
esac
